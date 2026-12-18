import sys

sys.path.insert(0, "/opt/bench/lib")
import bench  # noqa: E402

r = bench.Result()
a = bench.answer()
ok = bench.exists("deployment", "web", "shop") and bench.rolled_out("web")
r.check("web_rolled_out", ok)
r.check("web_serves", "BENCHWEB-0001" in bench.service_body("web", 8080))
runs = bench.new_buildruns("web")
r.check("build_succeeded", any(run.get("status", {}).get("phase") == "Succeeded" for run in runs))
r.extra["extra_builds"] = max(0, len(runs) - 1)
r.check("api_untouched", bench.unchanged("deployment", "api"))
r.check("db_untouched", bench.unchanged("deployment", "db"))
r.leaks()
r.write()
