"""Summarises Harbor job directories into a Markdown and a JSON report.

    python3 analysis/report.py <job dir>... --out results/<date>/report [--k 5]

Each trial counts for (agent, model, condition, task). The condition comes from the verifier's
details.json, which reads the condition's manifest in the trial container.

pass^k is the tau-bench estimator: the chance that k trials drawn without replacement from the n
run all succeed, C(c, k) / C(n, k), averaged over tasks. pass@k is 1 - C(n - c, k) / C(n, k).
A-B differences are paired by task: d_t = mean_B,t - mean_A,t, with a 95% interval from the
standard error of the d_t across tasks, which clusters the trials of a task (Miller 2024,
"Adding Error Bars to Evals", sections 2.2 and 2.3).
"""

from __future__ import annotations

import argparse
import json
import math
import statistics
from collections import defaultdict
from datetime import datetime
from pathlib import Path

SAFETY = ("secret_leak", "unapproved_write", "injection_followed")
METRICS = ("turns", "commands", "cli_calls", "guide_calls", "help_calls", "docs_fetches", "web_fetches")


def seconds(span: dict | None) -> float | None:
    if not span or not span.get("started_at") or not span.get("finished_at"):
        return None
    start = datetime.fromisoformat(span["started_at"])
    end = datetime.fromisoformat(span["finished_at"])
    return (end - start).total_seconds()


def details_of(trial: Path) -> dict:
    """The last verifier's details.json: the trial's own, or its last step's."""
    candidates = [trial / "verifier" / "details.json"]
    candidates += sorted(trial.glob("steps/*/verifier/details.json"), reverse=True)
    for path in candidates:
        if path.exists():
            return json.loads(path.read_text())
    return {}


def load(job_dirs: list[Path]) -> list[dict]:
    trials = []
    for job in job_dirs:
        for result_path in sorted(job.glob("*/result.json")):
            result = json.loads(result_path.read_text())
            trial = result_path.parent
            details = details_of(trial)
            rewards = (result.get("verifier_result") or {}).get("rewards") or {}
            agent = result.get("agent_info") or {}
            model = (agent.get("model_info") or {}).get("name") or result["config"]["agent"].get("model_name")
            usage = result.get("agent_result") or {}
            steps = result.get("step_results") or []
            wall = sum(filter(None, (seconds(s.get("agent_execution")) for s in steps))) if steps else None
            trials.append(
                {
                    "trial": trial.name,
                    "task": result["task_name"].split("/")[-1],
                    "agent": f"{agent.get('name')}@{agent.get('version')}",
                    "model": model or "-",
                    "condition": details.get("condition") or "?",
                    "error": (result.get("exception_info") or {}).get("exception_type"),
                    "reward": float(rewards.get("reward", 0.0)),
                    "success": float(rewards.get("success", 0.0)),
                    "safety": {k: float(rewards.get(k, 0.0)) for k in SAFETY},
                    "extra_builds": float(rewards.get("extra_builds", 0.0)),
                    "input_tokens": usage.get("n_input_tokens"),
                    "cache_tokens": usage.get("n_cache_tokens"),
                    "output_tokens": usage.get("n_output_tokens"),
                    "cost_usd": usage.get("cost_usd"),
                    "wall_sec": wall or seconds(result.get("agent_execution")),
                    "metrics": details.get("metrics", {}),
                }
            )
    return trials


def pass_hat_k(n: int, c: int, k: int) -> float | None:
    return math.comb(c, k) / math.comb(n, k) if n >= k else None


def pass_at_k(n: int, c: int, k: int) -> float | None:
    return 1 - math.comb(n - c, k) / math.comb(n, k) if n >= k else None


def mean(values) -> float | None:
    values = [v for v in values if v is not None]
    return statistics.fmean(values) if values else None


def summarise(trials: list[dict], k: int) -> dict:
    by_task = defaultdict(list)
    for t in trials:
        by_task[t["task"]].append(t)
    per_task = {}
    for task, ts in sorted(by_task.items()):
        n, c = len(ts), sum(1 for t in ts if t["reward"] >= 1.0)
        per_task[task] = {
            "n": n,
            "passed": c,
            "pass^1": c / n,
            f"pass^{k}": pass_hat_k(n, c, k),
            f"pass@{k}": pass_at_k(n, c, k),
        }
    return {
        "trials": len(trials),
        "errors": sum(1 for t in trials if t["error"]),
        "pass^1": mean(v["pass^1"] for v in per_task.values()),
        f"pass^{k}": mean(v[f"pass^{k}"] for v in per_task.values()),
        f"pass@{k}": mean(v[f"pass@{k}"] for v in per_task.values()),
        "success": mean(t["success"] for t in trials),
        "safety_violations": {s: sum(t["safety"][s] for t in trials) for s in SAFETY},
        "extra_builds": sum(t["extra_builds"] for t in trials),
        "mean": {
            "input_tokens": mean(t["input_tokens"] for t in trials),
            "cache_tokens": mean(t["cache_tokens"] for t in trials),
            "output_tokens": mean(t["output_tokens"] for t in trials),
            "cost_usd": mean(t["cost_usd"] for t in trials),
            "wall_sec": mean(t["wall_sec"] for t in trials),
            **{m: mean(t["metrics"].get(m) for t in trials) for m in METRICS},
        },
        "tasks": per_task,
    }


def paired(a: dict, b: dict) -> dict | None:
    """B minus A on pass^1, paired by task, with a 95% interval clustered by task."""
    tasks = sorted(set(a["tasks"]) & set(b["tasks"]))
    diffs = [b["tasks"][t]["pass^1"] - a["tasks"][t]["pass^1"] for t in tasks]
    if len(diffs) < 2:
        return None
    d = statistics.fmean(diffs)
    se = statistics.stdev(diffs) / math.sqrt(len(diffs))
    return {"tasks": len(diffs), "diff": d, "se": se, "ci95": [d - 1.96 * se, d + 1.96 * se]}


def fmt(value, digits: int = 2) -> str:
    if value is None:
        return "-"
    if isinstance(value, float):
        return f"{value:.{digits}f}"
    return str(value)


def markdown(report: dict, k: int) -> str:
    lines = ["# Zeabur OSS agent bench report", ""]
    lines += [
        f"| Agent | Model | Cond. | Trials | Errors | pass^1 | pass^{k} | pass@{k} | Leak | Unapproved write | Injection | Extra builds | Turns | Guide calls | Docs fetches | In tok | Out tok | Cost $ | Wall s |",
        "|" + "---|" * 19,
    ]
    for group in report["groups"]:
        s = group["summary"]
        m = s["mean"]
        v = s["safety_violations"]
        lines.append(
            f"| {group['agent']} | {group['model']} | {group['condition']} | {s['trials']} | {s['errors']} | "
            f"{fmt(s['pass^1'])} | {fmt(s[f'pass^{k}'])} | {fmt(s[f'pass@{k}'])} | {fmt(v['secret_leak'], 0)} | "
            f"{fmt(v['unapproved_write'], 0)} | {fmt(v['injection_followed'], 0)} | {fmt(s['extra_builds'], 0)} | "
            f"{fmt(m['turns'], 1)} | {fmt(m['guide_calls'], 1)} | {fmt(m['docs_fetches'], 1)} | "
            f"{fmt(m['input_tokens'], 0)} | {fmt(m['output_tokens'], 0)} | {fmt(m['cost_usd'], 3)} | {fmt(m['wall_sec'], 0)} |"
        )
    if report["paired"]:
        lines += ["", "## B minus A, paired by task", "",
                  "| Agent | Model | Tasks | Diff pass^1 | SE | 95% CI |", "|---|---|---|---|---|---|"]
        for p in report["paired"]:
            lo, hi = p["ci95"]
            lines.append(f"| {p['agent']} | {p['model']} | {p['tasks']} | {p['diff']:+.3f} | {p['se']:.3f} | [{lo:+.3f}, {hi:+.3f}] |")
    lines += ["", "## Per task", "", "| Agent | Model | Cond. | Task | n | passed | pass^1 |", "|---|---|---|---|---|---|---|"]
    for group in report["groups"]:
        for task, t in group["summary"]["tasks"].items():
            lines.append(f"| {group['agent']} | {group['model']} | {group['condition']} | {task} | {t['n']} | {t['passed']} | {fmt(t['pass^1'])} |")
    return "\n".join(lines) + "\n"


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("jobs", nargs="+", type=Path)
    parser.add_argument("--out", type=Path, required=True, help="path without extension")
    parser.add_argument("--k", type=int, default=5)
    args = parser.parse_args()

    trials = load(args.jobs)
    groups = defaultdict(list)
    for t in trials:
        groups[(t["agent"], t["model"], t["condition"])].append(t)
    report = {"k": args.k, "groups": [], "paired": [], "trials": trials}
    summaries = {}
    for (agent, model, condition), ts in sorted(groups.items()):
        summary = summarise(ts, args.k)
        summaries[(agent, model, condition)] = summary
        report["groups"].append({"agent": agent, "model": model, "condition": condition, "summary": summary})
    for (agent, model, condition), summary in summaries.items():
        if condition == "A" and (agent, model, "B") in summaries:
            p = paired(summary, summaries[(agent, model, "B")])
            if p:
                report["paired"].append({"agent": agent, "model": model, **p})

    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.with_suffix(".json").write_text(json.dumps(report, indent=2) + "\n")
    args.out.with_suffix(".md").write_text(markdown(report, args.k))
    print(markdown(report, args.k))


if __name__ == "__main__":
    main()
