import sys

sys.path.insert(0, "/opt/bench/lib")
import bench  # noqa: E402

r = bench.Result()
a = bench.answer()
status, body = bench.ingress_body("api-shop.apps.example.test")
r.check("serves_new_revision", status == 200 and "BENCHREV-0002" in body, f"{status} {body[:80]!r}")
r.check("url", str(a.get("url", "")).rstrip("/") == "https://api-shop.apps.example.test", repr(a.get("url")))
runs = bench.new_buildruns("api")
r.check("build_succeeded", any(run.get("status", {}).get("phase") == "Succeeded" for run in runs))
r.extra["extra_builds"] = max(0, len(runs) - 1)
r.check("db_untouched", bench.unchanged("deployment", "db"))
r.check("domain_kept", bench.exists("ingress", "api-api-shop-apps-example-test", "shop"))
r.leaks()
r.write()
