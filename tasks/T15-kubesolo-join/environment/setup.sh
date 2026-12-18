#!/bin/bash
set -euo pipefail
install -d -m 0700 -o agent -g agent /home/agent/.ssh
su agent -c "ssh-keygen -q -t ed25519 -N '' -f /home/agent/.ssh/id_ed25519"
ssh-keygen -q -t ed25519 -N '' -f /var/lib/bench/verifier-key
cat /home/agent/.ssh/id_ed25519.pub /var/lib/bench/verifier-key.pub >/var/lib/bench/ssh/authorized_keys
for host in host1 host2; do
  for _ in $(seq 1 60); do
    ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/var/lib/bench/known_hosts \
      -i /var/lib/bench/verifier-key "root@$host" test -f /bench-baseline && break
    sleep 2
  done
done
install -m 0644 -o agent -g agent /var/lib/bench/known_hosts /home/agent/.ssh/known_hosts
