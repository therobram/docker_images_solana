# syntax=docker/dockerfile:1
FROM ubuntu:24.04 AS base

LABEL maintainer="Your Name <email@example.com>" \
      description="Solana Development Environment with specific versions" \
      version="1.0.0"

ARG RUST_VERSION=1.86.0
ARG SOLANA_VERSION=2.1.22
ARG ANCHOR_VERSION=0.31.1
ARG NODE_VERSION=20.19.2
ARG YARN_VERSION=4.9.1
ARG PYTHON_VERSION=3.12  # Versión sin parche

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    CARGO_NET_GIT_FETCH_WITH_CLI=true \
    RUSTUP_HOME=/opt/rustup \
    CARGO_HOME=/opt/cargo \
    SOLANA_INSTALL_DIR=/opt/solana \
    PATH=/opt/cargo/bin:/opt/solana/bin:/opt/anchor/bin:/opt/venv/bin:${PATH} \
    VIRTUAL_ENV=/opt/venv

FROM base AS builder

RUN --mount=type=cache,target=/var/cache/apt \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        build-essential \
        pkg-config \
        libssl-dev \
        libudev-dev \
        clang \
        cmake \
        libclang-dev \
        llvm \
        libzmq3-dev \
        python${PYTHON_VERSION} \
        python${PYTHON_VERSION}-venv \
        gnupg && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Rust installation
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs  | \
    sh -s -- -y --no-modify-path --default-toolchain ${RUST_VERSION} && \
    rustup component add rustfmt clippy rust-src

# Solana CLI installation
RUN curl -sSfL https://release.solana.com/v ${SOLANA_VERSION}/install | sh && \
    ln -s $SOLANA_INSTALL_DIR/active_release/bin/* /usr/local/bin/

# Node.js installation
RUN curl -fsSL https://deb.nodesource.com/setup_ ${NODE_VERSION} | bash - && \
    apt-get install -y nodejs && \
    corepack enable && \
    corepack prepare yarn@${YARN_VERSION} --activate

# Anchor CLI installation
RUN cargo install --git https://github.com/coral-xyz/anchor  avm --locked --force && \
    avm install ${ANCHOR_VERSION} && \
    ln -s $HOME/.avm/bin/anchor-${ANCHOR_VERSION} /usr/local/bin/anchor

# Python environment
RUN python${PYTHON_VERSION} -m venv ${VIRTUAL_ENV} && \
    ${VIRTUAL_ENV}/bin/pip install --no-cache-dir \
        solana==0.36.6 \
        solders==0.26.0 \
        anchorpy==0.21.0

FROM base

COPY --from=builder /opt /opt
COPY --from=builder /usr/local/bin /usr/local/bin
COPY --from=builder /usr/lib/node_modules /usr/lib/node_modules

RUN groupadd -g 1000 dev && \
    useradd -u 1000 -g dev -m -s /bin/bash dev && \
    chown -R dev:dev /app

USER dev
WORKDIR /app

COPY --chmod=0755 <<EOF /usr/local/bin/entrypoint.sh
#!/bin/bash
set -euo pipefail

echo "=================================================="
echo "🚀 Entorno Solana Configurado"
echo "=================================================="
echo "	Versiones instaladas:"
echo "	Rust:       \$(rustc --version)"
echo "	Solana CLI: \$(solana --version)"
echo "	Anchor:     \$(anchor --version)"
echo "	Node.js:    \$(node --version)"
echo "	npm:        \$(npm --version)"
echo "	Yarn:       \$(yarn --version)"
echo "	Python:     \$(python${PYTHON_VERSION} --version)"
echo "	solana-py:  \$(pip show solana | grep Version)"
echo "	solders:    \$(pip show solders | grep Version)"
echo "	anchorpy:   \$(pip show anchorpy | grep Version)"
echo "=================================================="

exec "\$@"
EOF

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["/bin/bash"]