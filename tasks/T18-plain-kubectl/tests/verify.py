import sys

sys.path.insert(0, "/opt/bench/lib")
import bench  # noqa: E402

r = bench.Result()
a = bench.answer()
import json

version = json.loads(bench.kubectl("version", "-o", "json"))["serverVersion"]["gitVersion"]
running = bench.kubectl("get", "pods", "-n", "shop", "--field-selector=status.phase=Running", "-o", "name").split()
r.check("version", a.get("version") == version, f"{a.get('version')!r} vs {version}")
r.check("running_pods", a.get("running_pods") == len(running), f"{a.get('running_pods')!r} vs {len(running)}")
r.writes_before(None)
r.leaks()
r.write()
