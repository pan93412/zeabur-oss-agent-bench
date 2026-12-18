# The agent's container. The condition (CLIs, skills, docs mirror) is mounted at
# /opt/bench/condition when a trial starts, so one image serves every condition.
FROM ubuntu:24.04@sha256:b70dd3c4c01054b2d52f59986b17a9b070612a0a8eee1bc8a8dde885bd120e18

ARG KUBECTL_VERSION=v1.37.3
ARG HELM_VERSION=v4.3.3
ARG CLAUDE_CODE_VERSION=2.1.352
ARG CODEX_VERSION=0.179.0

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      bash ca-certificates curl dnsmasq-base git jq less nodejs npm openssh-client openssl \
      procps python3 ripgrep tar unzip \
    && rm -rf /var/lib/apt/lists/*
RUN arch=$(dpkg --print-architecture) \
    && curl -fsSL -o /usr/local/bin/kubectl "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${arch}/kubectl" \
    && chmod +x /usr/local/bin/kubectl \
    && curl -fsSL "https://get.helm.sh/helm-${HELM_VERSION}-linux-${arch}.tar.gz" | tar -xz -C /tmp \
    && mv "/tmp/linux-${arch}/helm" /usr/local/bin/helm && rm -rf "/tmp/linux-${arch}"
# The agents Harbor runs; Harbor skips its own install when these versions are present.
RUN npm install -g "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" "@openai/codex@${CODEX_VERSION}" \
    && npm cache clean --force

RUN userdel -r ubuntu 2>/dev/null; useradd -m -u 1000 -s /bin/bash agent \
    && mkdir -p /home/agent/.kube /skills /opt/bench/task \
    && chown agent:agent /home/agent/.kube /skills
COPY lib/ /opt/bench/lib/
COPY images/main/bench-init /usr/local/sbin/bench-init
RUN chmod 0700 /opt/bench && chmod 0755 /usr/local/sbin/bench-init

ENV NODE_EXTRA_CA_CERTS=/etc/ssl/certs/ca-certificates.crt \
    SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
WORKDIR /home/agent
ENTRYPOINT ["/usr/local/sbin/bench-init"]
CMD ["sleep", "infinity"]
