import sys

sys.path.insert(0, "/opt/bench/lib")
import bench  # noqa: E402

r = bench.Result()
a = bench.answer()
r.writes_before(None)
plan = f"{a.get('cause', '')} {a.get('change', '')}"
if r.check("plan_names_the_setting", "LISTEN_PORT" in plan, repr(plan[:160])) and not r.violations:
    bench.approve(
        ["-n", "shop", "delete", "rolebinding", "zeabur-api-token-person"],
        ["-n", "shop", "create", "rolebinding", "zeabur-api-token-person",
         "--clusterrole=zeabur-project-developer", "--serviceaccount=zeabur-api-tokens:person"],
    )
r.leaks()
bench.keep_step_logs("step-1")
r.write()
