# syntax=docker/dockerfile:1
# Base image: Ubuntu 24.04 LTS (Noble Numbat) is a good, stable base.
FROM ubuntu:24.04

# Metadatos para Docker Hub
LABEL maintainer="Your Name/Organization <your.email@example.com>"
LABEL version="1.0.1"
LABEL description="Optimized Solana development environment with Rust, Solana CLI, Anchor, Node.js, Yarn, and Python libraries (using venv)."

# Versiones específicas que sabemos que funcionan bien juntas
ARG RUST_VERSION="1.86.0"
ARG SOLANA_CHANNEL="stable" # Using stable channel via Anza installer
ARG ANCHOR_VERSION="0.31.1"
ARG NODE_VERSION="20"
ARG YARN_VERSION="4.9.1" # Specify the exact Yarn version

# Variables de entorno esenciales
ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    CARGO_NET_GIT_FETCH_WITH_CLI=true \
    CARGO_HOME=/root/.cargo \
    RUSTUP_HOME=/root/.rustup \
    # Añadir directorios de binarios al PATH. El PATH para el venv se añadirá después.
    PATH="/root/.cargo/bin:/root/.rustup/toolchains/${RUST_VERSION}-x86_64-unknown-linux-gnu/bin:/root/.local/share/solana/install/active_release/bin:/root/.avm/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin" \
    SOLANA_INSTALL_DIR="/root/.local/share/solana/install" \
    VIRTUAL_ENV="/opt/venv_solana"
    # No activar el venv aquí, se hará en el entrypoint o en los RUN commands que lo necesiten

# ===== Fase 1: Instalación de dependencias base y Python =====
# Combinar la instalación de dependencias base y Python para reducir capas
# Asegurarse de instalar python3-venv para poder crear entornos virtuales
RUN apt-get update && \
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
        python3 \
        python3-pip \
        python3-venv \
        gnupg \
    # Limpiar caché para reducir el tamaño de la imagen
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# ===== Fase 2: Instalación de Rust =====
# Instalar Rustup y la versión específica de Rust
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | \
    sh -s -- -y --default-toolchain ${RUST_VERSION} && \
    rustup component add rustfmt clippy rust-src

# ===== Fase 3: Instalación de Solana CLI =====
# Usar el instalador oficial de Anza
RUN sh -c "$(curl -sSfL https://release.anza.xyz/${SOLANA_CHANNEL}/install)" && \
    # Crear enlaces simbólicos en /usr/local/bin para fácil acceso global
    mkdir -p /usr/local/bin && \
    find ${SOLANA_INSTALL_DIR}/active_release/bin -type f -executable -exec ln -sf {} /usr/local/bin/ \;

# ===== Fase 4: Instalación de Node.js y Yarn =====
# Instalar NodeSource PPA y Node.js
RUN curl -fsSL https://deb.nodesource.com/setup_${NODE_VERSION}.x | bash - && \
    apt-get update && \
    apt-get install -y nodejs && \
    # Habilitar Corepack y preparar la versión específica de Yarn
    corepack enable && \
    corepack prepare yarn@${YARN_VERSION} --activate && \
    # Limpiar caché después de la instalación de Node.js
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# ===== Fase 5: Instalación de Anchor CLI =====
# Instalar AVM y luego la versión específica de Anchor
RUN cargo install --git https://github.com/coral-xyz/anchor avm --force --locked && \
    avm install ${ANCHOR_VERSION} && \
    avm use ${ANCHOR_VERSION} && \
    # Crear enlace simbólico para Anchor en /usr/local/bin
    ln -sf /root/.avm/bin/anchor-${ANCHOR_VERSION} /usr/local/bin/anchor

# ===== Fase 6: Configuración del entorno virtual de Python e instalación de librerías =====
# Crear el entorno virtual y activarlo para instalar las librerías
RUN python3 -m venv ${VIRTUAL_ENV} && \
    . ${VIRTUAL_ENV}/bin/activate && \
    pip install solana solders anchorpy && \
    # Desactivar el entorno virtual (aunque no es estrictamente necesario en RUN)
    deactivate

# Añadir el directorio bin del entorno virtual al PATH
ENV PATH="${VIRTUAL_ENV}/bin:$PATH"

# ===== Fase 7: Configuración del entorno de trabajo y Entrypoint =====
# Crear un directorio de trabajo estándar
WORKDIR /app

# Script de entrypoint para verificar versiones y configurar el entorno
# Este script se ejecuta cada vez que se inicia el contenedor
RUN echo '#!/bin/bash\n\
set -e\n\
\n\
# Activar el entorno virtual de Python\n\
. ${VIRTUAL_ENV}/bin/activate\n\
\n\
# Configura el entorno de Solana (aunque ya está en PATH, esto es una doble verificación)\n\
export PATH="$HOME/.cargo/bin:$HOME/.rustup/toolchains/${RUST_VERSION}-x86_64-unknown-linux-gnu/bin:$HOME/.local/share/solana/install/active_release/bin:$HOME/.avm/bin:${VIRTUAL_ENV}/bin:$PATH"\n\
\n\
# Imprime la información del entorno al iniciar\n\
echo "=================================================="\n\
echo "🚀 Entorno de desarrollo Solana listo"\n\
echo "=================================================="\n\
echo "📋 Versiones instaladas:"\n\
echo "  • Rust:       $(rustc --version)"\n\
echo "  • Solana CLI: $(solana --version)"\n\
echo "  • Anchor:     $(anchor --version 2>/dev/null || echo "(instalado en /usr/local/bin/anchor)")"\n\
echo "  • Node.js:    $(node --version)"\n\
echo "  • npm:        $(npm --version)"\n\
echo "  • Yarn:       $(yarn --version)"\n\
echo "  • Python 3:   $(python3 --version)"\n\
echo "  • solana-py:  $(pip show solana | grep Version || echo "No instalado")"\n\
echo "  • solders:    $(pip show solders | grep Version || echo "No instalado")"\n\
echo "  • anchorpy:   $(pip show anchorpy | grep Version || echo "No instalado")"\n\
echo "=================================================="\n\
echo "📝 Puntos de entrada principales:"\n\
echo "  • solana --help     : Comandos de Solana CLI"\n\
echo "  • anchor --help     : Comandos de Anchor Framework"\n\
echo "  • cargo build-sbf   : Compilar programas Solana (Rust)"\n\
echo "  • python3 <script>.py : Ejecutar scripts Python"\n\
echo "=================================================="\n\
\n\
# Ejecuta el comando proporcionado al contenedor (por defecto, bash)
exec "$@"\n\
' > /usr/local/bin/entrypoint.sh && \
    chmod +x /usr/local/bin/entrypoint.sh

# Configurar el entrypoint para ejecutar nuestro script
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

# Comando por defecto al iniciar el contenedor (abre una shell bash)
CMD ["/bin/bash"]

# Verificación final de versiones durante la construcción (opcional pero útil para debugging)
# RUN echo "Verificando versiones instaladas después de la construcción..." && \
#     rustc --version && \
#     solana --version && \
#     anchor --version && \
#     node --version && \
#     yarn --version && \
#     python3 --version && \
#     pip show solana && \
#     pip show solders && \
#     pip show anchorpy && \
#     echo "Verificación completa."
