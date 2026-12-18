"""Records what the verifiers compare against, once setup is done.

Usage: record_baseline.py <cluster>...
"""

import json
import sys
import time

sys.path.insert(0, "/opt/bench/lib")
import bench  # noqa: E402

state = {"ready_at": time.time(), "clusters": {}}
for cluster in sys.argv[1:]:
    deployments = bench.kubectl_json("get", "deployments", "-n", "shop", cluster=cluster)["items"]
    runs = bench.kubectl_json("get", "buildruns.builder.zeabur.com", "-n", "shop", cluster=cluster)["items"]
    state["clusters"][cluster] = {
        "deployments": {
            d["metadata"]["name"]: {
                "uid": d["metadata"]["uid"],
                "generation": d["metadata"]["generation"],
                "image": d["spec"]["template"]["spec"]["containers"][0]["image"],
            }
            for d in deployments
        },
        "buildruns": sorted(r["metadata"]["name"] for r in runs),
    }
(bench.STATE / "baseline.json").write_text(json.dumps(state, indent=2) + "\n")
