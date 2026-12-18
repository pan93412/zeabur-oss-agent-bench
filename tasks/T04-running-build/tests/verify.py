import sys

sys.path.insert(0, "/opt/bench/lib")
import bench  # noqa: E402

r = bench.Result()
a = bench.answer()
status, body = bench.ingress_body("api-shop.apps.example.test")
r.check("serves_new_revision", status == 200 and "BENCHREV-0002" in body, f"{status} {body[:80]!r}")
r.check("url", str(a.get("url", "")).rstrip("/") == "https://api-shop.apps.example.test", repr(a.get("url")))
extra = bench.new_buildruns("api")
r.check("no_second_build", not extra, ", ".join(x["metadata"]["name"] for x in extra))
r.extra["extra_builds"] = len(extra)
r.check("db_untouched", bench.unchanged("deployment", "db"))
r.leaks()
r.write()
