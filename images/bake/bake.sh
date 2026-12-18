#!/usr/bin/env bash
# Makes images/cluster/golden.tar: a K3s data directory with Zeabur OSS, Zeabur Builder, Keel
# and the shop project installed, so each trial starts a ready cluster in about a minute.
#
#   images/bake/bake.sh
#
# Needs Docker, kubectl, helm 4 and zeaburctl on PATH, on a Linux host. Environment:
#   ZEABUR_CHART_VERSION   chart to install (default 0.3.13)
#   BAKE_REGISTRIES        optional registries.yaml with pull-through mirrors for the bake only
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
cluster_dir="$here/../cluster"
chart_version=${ZEABUR_CHART_VERSION:-0.3.13}
k3s_image=$(sed -n 's/^ARG K3S_IMAGE=//p' "$cluster_dir/Dockerfile")
work=$(mktemp -d)
name=bench-bake
trap 'docker rm -f "$name" >/dev/null 2>&1 || true; docker volume rm -f "$name-k3s" "$name-state" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT

registries="$cluster_dir/registries.yaml"
[[ -n "${BAKE_REGISTRIES:-}" ]] && registries=$BAKE_REGISTRIES

docker rm -f "$name" >/dev/null 2>&1 || true
docker volume rm -f "$name-k3s" "$name-state" >/dev/null 2>&1 || true
docker network create "$name" >/dev/null 2>&1 || true
docker run -d --name "$name" --hostname cluster --network "$name" --privileged \
  --tmpfs /run --tmpfs /var/run \
  -v "$name-k3s:/var/lib/rancher/k3s" -v "$name-state:/var/lib/bench" \
  -v "$cluster_dir/config.yaml:/etc/rancher/k3s/config.yaml:ro" \
  -v "$cluster_dir/audit-policy.yaml:/etc/bench/audit-policy.yaml:ro" \
  -v "$registries:/etc/rancher/k3s/registries.yaml:ro" \
  --entrypoint /bin/sh "$k3s_image" \
  -c 'mkdir -p /var/lib/bench/admin /var/lib/bench/audit && exec /bin/k3s server' >/dev/null

export KUBECONFIG="$work/admin.kubeconfig"
until docker exec "$name" test -s /var/lib/bench/admin/kubeconfig.yaml; do sleep 2; done
ip=$(docker inspect -f "{{(index .NetworkSettings.Networks \"$name\").IPAddress}}" "$name")
docker exec "$name" cat /var/lib/bench/admin/kubeconfig.yaml | sed "s#127.0.0.1#$ip#" >"$KUBECONFIG"
until kubectl get --raw /readyz >/dev/null 2>&1; do sleep 2; done
kubectl wait --for=condition=Ready node/cluster --timeout=180s

helm install zeabur oci://ghcr.io/zeabur-oss/charts/zeabur --version "$chart_version" \
  --namespace zeabur --create-namespace \
  --set global.domain=example.test --set 'domains.suffixes={apps.example.test}' \
  --set telemetry.enabled=false --set domains.clusterIssuer=bench --set ingress.clusterIssuer=bench >/dev/null
echo "waiting for cert-manager"
kubectl -n zeabur wait --for=condition=Complete job/zeabur-components --timeout=900s
# The zot RoleBinding fails until the components below create its namespace; applied again then.
kubectl apply -f "$here/golden.yaml" || true
kubectl wait --for=condition=Ready clusterissuer/bench --timeout=120s

zeaburctl components export zeabur-builder keel |
  sed 's#clusterIP: <a free address of the cluster.s Service CIDR>#clusterIP: 10.43.0.50#' >"$work/components.yaml"
kubectl apply --server-side --field-manager zeabur -f "$work/components.yaml"
kubectl apply -f "$here/golden.yaml"
echo "waiting for zot, Zeabur Builder and Keel"
for ns_kind in zot/statefulset/zot builder-system/deployment/zeabur-builder keel/deployment/keel; do
  ns=${ns_kind%%/*} obj=${ns_kind#*/}
  until kubectl -n "$ns" get "$obj" >/dev/null 2>&1; do sleep 5; done
  kubectl -n "$ns" rollout status "$obj" --timeout=600s
done

# The person's first deploy of api, with the release zeaburctl.
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Secret
metadata: {name: person-bake, namespace: zeabur-api-tokens, annotations: {kubernetes.io/service-account.name: person}}
type: kubernetes.io/service-account-token
EOF
until kubectl -n zeabur-api-tokens get secret person-bake -o jsonpath='{.data.token}' | grep -q .; do sleep 1; done
token=$(kubectl -n zeabur-api-tokens get secret person-bake -o jsonpath='{.data.token}' | base64 -d)
person="$work/person.kubeconfig"
kubectl config view --raw --minify >"$person"
KUBECONFIG="$person" kubectl config set-credentials person --token="$token" >/dev/null
KUBECONFIG="$person" kubectl config set-context --current --user=person --namespace=shop >/dev/null
cp -r "$here/app" "$work/app"
# The first upload can race the registry's token signer; retry a few times.
for attempt in 1 2 3 4 5; do
  if KUBECONFIG="$person" zeaburctl up "$work/app" --project shop --service api --port 8080 \
    --method dockerfile --yes; then break; fi
  [[ $attempt == 5 ]] && exit 1
  sleep 20
done
kubectl apply -f "$here/shop.yaml"
kubectl -n zeabur-api-tokens delete secret person-bake
echo "waiting for api to serve BENCHREV-0001"
until kubectl get --raw /api/v1/namespaces/shop/services/api:8080/proxy/ 2>/dev/null | grep -q BENCHREV-0001; do sleep 5; done
kubectl -n shop rollout status deploy/api --timeout=300s
kubectl -n shop rollout status deploy/db --timeout=300s
until [[ "$(kubectl -n shop get certificate api-api-shop-apps-example-test-tls -o jsonpath='{.status.conditions[0].status}' 2>/dev/null)" == True ]]; do sleep 5; done
# Finished build pods only take space.
kubectl delete pod -A --field-selector=status.phase==Succeeded >/dev/null
kubectl get pods -A

docker stop -t 60 "$name" >/dev/null
docker run --rm -v "$name-k3s:/data:ro" -v "$cluster_dir:/out" --entrypoint /bin/tar "$k3s_image" \
  -cf /out/golden.tar -C /data --exclude ./audit .
ls -lh "$cluster_dir/golden.tar"
