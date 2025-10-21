# syntax=docker/dockerfile:1

# ===== Stage 1: Builder =====
FROM ubuntu:24.04 AS builder

LABEL maintainer="Your Name <your.email@example.com>"
LABEL description="Entorno profesional Solana: Rust, Solana CLI, Anchor, Node, Yarn, Python (venv)"
LABEL version="2.0.0"

ARG RUST_VERSION="1.86.0"
ARG SOLANA_CHANNEL="stable"
ARG ANCHOR_VERSION="0.31.1"
ARG NODE_VERSION="20"
ARG YARN_VERSION="1.22.19"
ARG PYTHON_VERSION="3"
ARG VENV_PATH="/opt/venv"

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    CARGO_HOME=/usr/local/cargo \
    RUSTUP_HOME=/usr/local/rustup \
    PATH=/usr/local/cargo/bin:/usr/local/bin:$PATH

# 1. Instalar dependencias base y soporte Python venv
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      build-essential curl git pkg-config \
      libssl-dev libudev-dev clang cmake libclang-dev llvm libzmq3-dev \
      libprotobuf-dev protobuf-compiler \
      python${PYTHON_VERSION} python${PYTHON_VERSION}-venv python3-pip \
      gnupg bzip2 unzip && \
    rm -rf /var/lib/apt/lists/*

# 2. Instalar Rust
RUN curl -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path --default-toolchain ${RUST_VERSION} && \
    rustup component add rustfmt clippy && \
    rustc --version

# 3. Instalar Solana CLI (Anza)
RUN sh -c "$(curl -sSfL https://release.anza.xyz/${SOLANA_CHANNEL}/install)" && \
    find /root/.local/share/solana/install/active_release/bin -type f -exec ln -sf {} /usr/local/bin/ \; && \
    solana --version

# 4. Instalar Node.js & Yarn clásico
RUN curl -fsSL https://deb.nodesource.com/setup_${NODE_VERSION}.x | bash - && \
    apt-get install -y --no-install-recommends nodejs && \
    npm install -g yarn@${YARN_VERSION} && \
    node --version && yarn --version && \
    rm -rf /var/lib/apt/lists/*

# 5. Instalar Anchor CLI (AVM)
RUN cargo install --git https://github.com/coral-xyz/anchor avm --locked --force && \
    avm install ${ANCHOR_VERSION} && \
    avm use ${ANCHOR_VERSION} && \
    ln -sf /root/.avm/bin/anchor-${ANCHOR_VERSION} /usr/local/bin/anchor && \
    anchor --version

# 6. Crear Python venv e instalar librerías Solana
RUN python${PYTHON_VERSION} -m venv ${VENV_PATH} && \
    . ${VENV_PATH}/bin/activate && \
    pip install --upgrade pip setuptools wheel && \
    pip install --no-cache-dir solders solana anchorpy[cli,pytest] black mypy ipython jupyter && \
    deactivate

# ===== Stage 2: Release =====
FROM ubuntu:24.04 AS release

LABEL maintainer="Your Name <your.email@example.com>"
LABEL description="Entorno compacto Solana Pro"
LABEL version="2.0.0"

ARG VENV_PATH="/opt/venv"

# Copiar artefactos del builder
COPY --from=builder /usr/local/cargo /usr/local/cargo
COPY --from=builder /usr/local/rustup /usr/local/rustup
COPY --from=builder /usr/local/bin /usr/local/bin
COPY --from=builder /root/.local/share/solana/install /root/.local/share/solana/install
COPY --from=builder ${VENV_PATH} ${VENV_PATH}

# Variables de entorno
ENV PATH=${VENV_PATH}/bin:/usr/local/bin:/usr/local/cargo/bin:$PATH \
    CARGO_HOME=/usr/local/cargo \
    RUSTUP_HOME=/usr/local/rustup \
    SOLANA_INSTALL_DIR=/root/.local/share/solana/install

# Script de entrypoint
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# Crear usuario no-root y directorios de trabajo
RUN useradd -m devuser && \
    mkdir -p /home/devuser/app /home/devuser/programs /home/devuser/tests && \
    chown -R devuser:devuser /home/devuser

# Cambiar a usuario no-root
USER devuser
WORKDIR /home/devuser/app

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["bash"]
