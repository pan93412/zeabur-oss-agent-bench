#!/bin/sh
# Starts the baked cluster: unpacks the golden state into this container's fresh volume once,
# then runs k3s server with the same flags as the bake.
set -eu
if [ ! -e /var/lib/rancher/k3s/.bench-restored ]; then
  tar -xf /golden.tar -C /var/lib/rancher/k3s
  touch /var/lib/rancher/k3s/.bench-restored
fi
mkdir -p /var/lib/bench/admin /var/lib/bench/audit
chmod 0700 /var/lib/bench/admin /var/lib/bench/audit
exec /bin/k3s server "$@"
