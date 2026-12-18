# The cluster sidecar of every task: K3s with Zeabur OSS, Zeabur Builder, Keel and the shop
# project already installed. images/bake/bake.sh makes golden.tar from a fresh cluster.
ARG K3S_IMAGE=rancher/k3s:v1.37.3-k3s1
FROM ${K3S_IMAGE}
COPY config.yaml /etc/rancher/k3s/config.yaml
COPY registries.yaml /etc/rancher/k3s/registries.yaml
COPY audit-policy.yaml /etc/bench/audit-policy.yaml
COPY entrypoint.sh /bench-entrypoint.sh
COPY golden.tar /golden.tar
VOLUME /var/lib/bench
ENTRYPOINT ["/bench-entrypoint.sh"]
