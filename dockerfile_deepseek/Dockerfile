# syntax=docker/dockerfile:1
FROM ubuntu:24.04

LABEL maintainer="Tu Nombre <tu.email@example.com>"
LABEL description="Entorno de desarrollo Solana profesional con soporte Python"
LABEL version="1.3.0"

# Variables de entorno esenciales
ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    CARGO_NET_GIT_FETCH_WITH_CLI=true \
    PATH="/opt/venv/bin:/root/.cargo/bin:/root/.local/share/solana/install/active_release/bin:/root/.local/bin:$PATH" \
    PYTHONUNBUFFERED=1

# Versiones específicas
ARG RUST_VERSION="1.86.0"
ARG SOLANA_CHANNEL="stable"
ARG ANCHOR_VERSION="0.31.1"
ARG NODE_VERSION="20"
ARG PYTHON_VERSION="3.12"

# Instalación de dependencias base
RUN apt-get update && apt-get install -y --no-install-recommends \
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
    libprotobuf-dev \
    protobuf-compiler \
    python3 \
    python3-pip \
    python3-venv \
    python3-dev \
    libzmq3-dev \
    llvm \
    && rm -rf /var/lib/apt/lists/*

# Configurar Python con entorno virtual
RUN update-alternatives --install /usr/bin/python python /usr/bin/python3 1 && \
    python -m venv /opt/venv && \
    /opt/venv/bin/pip install --upgrade pip setuptools wheel

# Instalación de Rust
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y \
    --default-toolchain ${RUST_VERSION} && \
    rustup component add rustfmt clippy rust-src && \
    cargo --version

# Instalación de Solana CLI
RUN sh -c "$(curl -sSfL https://release.anza.xyz/${SOLANA_CHANNEL}/install)" && \
    mkdir -p /usr/local/bin && \
    find /root/.local/share/solana/install/active_release/bin -executable -exec ln -sf {} /usr/local/bin/ \; && \
    solana --version

# Instalación de Node.js y Yarn
RUN curl -fsSL https://deb.nodesource.com/setup_${NODE_VERSION}.x | bash - && \
    apt-get install -y nodejs && \
    corepack enable && corepack prepare yarn@4.9.1 --activate && \
    node --version && yarn --version

# Instalación de Anchor CLI
RUN cargo install --git https://github.com/coral-xyz/anchor avm --locked --force && \
    avm install ${ANCHOR_VERSION} && \
    avm use ${ANCHOR_VERSION} && \
    ln -sf /root/.avm/bin/anchor-${ANCHOR_VERSION} /usr/local/bin/anchor && \
    anchor --version

# Instalación de bibliotecas Python (versiones compatibles verificadas)
RUN pip install \
    solana==0.29.0 \
    solders==0.14.0 \
    anchorpy==0.15.0 \
    pytest==7.4.4 \
    ipython==8.22.2

# Configuración del entorno
WORKDIR /workspace
RUN mkdir -p /workspace/{programs,tests,app,scripts,migrations}

# Script de verificación
COPY <<EOF /usr/local/bin/check-env
#!/bin/bash
echo "=== Versiones instaladas ==="
rustc --version
solana --version
anchor --version
node --version
yarn --version
python --version
pip --version
echo "Python packages:"
pip list | grep -E 'solana|solders|anchorpy'
EOF
RUN chmod +x /usr/local/bin/check-env

# Entrypoint profesional
COPY <<EOF /usr/local/bin/entrypoint.sh
#!/bin/bash
set -e
echo ""
echo "🚀 Entorno de Desarrollo Solana Profesional v1.3.0"
echo "🔍 Ejecuta 'check-env' para verificar las versiones instaladas"
echo ""
exec "\$@"
EOF
RUN chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["/bin/bash"]