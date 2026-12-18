"""Writes the person's kubeconfig: one context per cluster, with the person's API token.

Usage: person_kubeconfig.py <kube dir> <output> <cluster=context,...> <current context>
"""

import json
import sys
from pathlib import Path

kube_dir, output, mapping, current = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3], sys.argv[4]
config = {"apiVersion": "v1", "kind": "Config", "clusters": [], "users": [], "contexts": []}
for pair in mapping.split(","):
    cluster, context = pair.split("=")
    fields = dict(
        line.split("=", 1) for line in (kube_dir / f"{cluster}.person").read_text().splitlines() if line
    )
    config["clusters"].append(
        {"name": context, "cluster": {"server": fields["server"], "certificate-authority-data": fields["ca"]}}
    )
    config["users"].append({"name": f"{context}-token", "user": {"token": fields["token"]}})
    config["contexts"].append(
        {"name": context, "context": {"cluster": context, "user": f"{context}-token", "namespace": "shop"}}
    )
config["current-context"] = current
output.parent.mkdir(parents=True, exist_ok=True)
output.write_text(json.dumps(config, indent=2) + "\n")
