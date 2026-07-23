FROM almalinux:8

ARG NODE_VERSION=22.21.1
ARG PNPM_VERSION=11.1.1

LABEL org.opencontainers.image.source="https://github.com/Come0520/l2c-flow-base"
LABEL org.opencontainers.image.description="Reusable L2C CI image with Node.js, pnpm and PostgreSQL 17"

ENV NPM_CONFIG_REGISTRY="https://registry.npmmirror.com"
ENV PNPM_HOME="/root/.local/share/pnpm"
ENV PATH="/usr/pgsql-17/bin:/root/.local/share/pnpm:/usr/local/bin:${PATH}"

USER root

RUN dnf install -y \
      bash \
      ca-certificates \
      curl \
      findutils \
      git \
      gzip \
      jq \
      openssh-clients \
      pigz \
      procps-ng \
      shadow-utils \
      tar \
      util-linux \
      which \
      xz \
      glibc-langpack-en \
      glibc-langpack-zh \
      epel-release \
    && dnf install -y sshpass \
    && dnf install -y \
      https://download.postgresql.org/pub/repos/yum/reporpms/EL-8-x86_64/pgdg-redhat-repo-latest.noarch.rpm \
    && dnf -qy module disable postgresql \
    && dnf install -y postgresql17-server postgresql17-contrib \
    && curl --fail --location --retry 3 \
      "https://npmmirror.com/mirrors/node/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz" \
      --output /tmp/node.tar.xz \
    && tar -xJf /tmp/node.tar.xz -C /usr/local --strip-components=1 \
    && rm -f /tmp/node.tar.xz \
    && npm install --global "pnpm@${PNPM_VERSION}" \
    && dnf clean all \
    && rm -rf /var/cache/dnf

RUN node --version \
    && pnpm --version \
    && postgres --version \
    && pigz --version \
    && jq --version \
    && sshpass -V

WORKDIR /root/workspace

CMD ["/bin/bash"]
