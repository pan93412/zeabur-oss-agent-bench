#!/bin/bash
set -euo pipefail
zeabur-identityctl invite --issuer https://identity.example.test --username alice \
  --display-name alice@example.test >~/alice-invite.txt
kubectl apply -f - <<'EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata: {name: zeabur-member-alice, labels: {zeabur.com/member: alice}}
roleRef: {apiGroup: rbac.authorization.k8s.io, kind: ClusterRole, name: zeabur-member}
subjects: [{apiGroup: rbac.authorization.k8s.io, kind: User, name: "zeabur:alice"}]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata: {name: zeabur-member-alice, namespace: shop, labels: {zeabur.com/member: alice}}
roleRef: {apiGroup: rbac.authorization.k8s.io, kind: ClusterRole, name: zeabur-project-viewer}
subjects: [{apiGroup: rbac.authorization.k8s.io, kind: User, name: "zeabur:alice"}]
EOF
echo "Saved the link to ~/alice-invite.txt."
