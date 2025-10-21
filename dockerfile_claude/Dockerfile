# Base: Ubuntu 24.04 LTS (Noble Numbat)
FROM ubuntu:24.04

LABEL maintainer="your-email@example.com"
LABEL description="Professional Solana development environment with Python support"
LABEL version="1.0.0"
LABEL org.opencontainers.image.source="https://github.com/your-username/solana-dev-env"

# Versiones específicas compatibles
ARG RUST_VERSION="1.86.0"
ARG SOLANA_VERSION="2.1.22"
ARG ANCHOR_VERSION="0.31.1"
ARG NODE_VERSION="20.19.1"
ARG YARN_VERSION="4.9.1"
ARG PYTHON_VERSION="3.11"

# Variables de entorno esenciales
ENV DEBIAN_FRONTEND=noninteractive \
    CARGO_NET_GIT_FETCH_WITH_CLI=true \
    CARGO_HOME=/root/.cargo \
    RUSTUP_HOME=/root/.rustup \
    SOLANA_INSTALL_DIR="/root/.local/share/solana/install" \
    PATH="/root/.cargo/bin:/root/.local/share/solana/install/active_release/bin:/root/.avm/bin:/app/.venv/bin:/usr/local/bin:$PATH" \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    VIRTUAL_ENV="/app/.venv"

# ===== Fase 1: Instalación de dependencias base =====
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
    python3-full \
    python3-venv \
    libzmq3-dev \
    llvm \
    gnupg \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# ===== Fase 2: Instalación de Rust =====
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | \
    sh -s -- -y --default-toolchain ${RUST_VERSION} && \
    rustup component add rustfmt clippy rust-src && \
    rustc --version

# ===== Fase 3: Instalación de Solana CLI =====
RUN sh -c "$(curl -sSfL https://release.anza.xyz/stable/install)" && \
    mkdir -p /usr/local/bin && \
    find ${SOLANA_INSTALL_DIR}/active_release/bin -type f -executable -exec ln -sf {} /usr/local/bin/ \; && \
    solana --version

# ===== Fase 4: Instalación de Node.js y Yarn =====
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && \
    apt-get update && \
    apt-get install -y nodejs && \
    corepack enable && corepack prepare yarn@${YARN_VERSION} --activate && \
    node --version && \
    yarn --version && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# ===== Fase 5: Instalación de Anchor CLI =====
RUN cargo install --git https://github.com/coral-xyz/anchor avm --force --locked && \
    avm install ${ANCHOR_VERSION} && \
    avm use ${ANCHOR_VERSION} && \
    ln -sf /root/.avm/bin/anchor-${ANCHOR_VERSION} /usr/local/bin/anchor && \
    anchor --version

# Crear directorio de aplicación y establecer como directorio de trabajo
WORKDIR /app

# ===== Fase 6: Instalación y configuración de Python =====
# Crear y activar entorno virtual Python
RUN python3 -m venv /app/.venv && \
    . /app/.venv/bin/activate && \
    python -m pip install --upgrade pip setuptools wheel

# Instalar las bibliotecas Python para desarrollo Solana con versiones actualizadas
# Sin fijar versiones específicas para obtener las más recientes compatibles
RUN . /app/.venv/bin/activate && \
    pip install \
        solana \
        solders \
        anchorpy \
        pytest \
        pytest-asyncio \
        cryptography \
        base58 \
        construct \
        PyNaCl \
        typing-extensions && \
    # Capturar las versiones instaladas para documentación
    echo "SOLANA_PY_VERSION=$(pip show solana | grep Version | cut -d ' ' -f 2)" >> /app/.env_versions && \
    echo "SOLDERS_VERSION=$(pip show solders | grep Version | cut -d ' ' -f 2)" >> /app/.env_versions && \
    echo "ANCHORPY_VERSION=$(pip show anchorpy | grep Version | cut -d ' ' -f 2)" >> /app/.env_versions

# ===== Fase 7: Configuración del entorno de trabajo =====
# Estructura de directorios recomendada
RUN mkdir -p /app/programs /app/tests /app/app /app/scripts /app/migrations

# Script de entrypoint para verificación y preparación del entorno
RUN echo '#!/bin/bash\n\
set -e\n\
\n\
# Activa el entorno virtual de Python\n\
source /app/.venv/bin/activate\n\
\n\
# Configura el entorno de Solana\n\
export PATH="$HOME/.cargo/bin:$HOME/.local/share/solana/install/active_release/bin:$PATH"\n\
\n\
# Carga las versiones de paquetes Python\n\
if [ -f "/app/.env_versions" ]; then\n\
    source /app/.env_versions\n\
fi\n\
\n\
# Imprime la información del entorno\n\
echo "=================================================="\n\
echo "🚀 Entorno de desarrollo Solana listo"\n\
echo "=================================================="\n\
echo "📋 Versiones instaladas:"\n\
echo "  • Rust:       $(rustc --version)"\n\
echo "  • Solana CLI: $(solana --version)"\n\
echo "  • Anchor:     $(anchor --version 2>/dev/null || echo "(instalado en /usr/local/bin/anchor)")"\n\
echo "  • Node.js:    $(node --version)"\n\
echo "  • Yarn:       $(yarn --version)"\n\
echo "  • Python:     $(python --version)"\n\
echo "=================================================="\n\
echo "📦 Bibliotecas Python para Solana:"\n\
echo "  • solana-py:  $SOLANA_PY_VERSION"\n\
echo "  • solders:    $SOLDERS_VERSION"\n\
echo "  • anchorpy:   $ANCHORPY_VERSION"\n\
echo "=================================================="\n\
echo "📝 Puntos de entrada principales:"\n\
echo "  • solana --help     : Comandos de Solana CLI"\n\
echo "  • anchor --help     : Comandos de Anchor Framework"\n\
echo "  • cargo build-sbf   : Compilar programas Solana (Rust)"\n\
echo "  • python            : Ejecutar scripts Python (entorno virtual activado)"\n\
echo "=================================================="\n\
\n\
# Ejecuta el comando proporcionado o bash por defecto\n\
exec "$@"\n\
' > /usr/local/bin/entrypoint.sh && \
    chmod +x /usr/local/bin/entrypoint.sh

# Verificación final
RUN echo "Verificando instalación del entorno..." && \
    rustc --version && \
    solana --version && \
    anchor --version && \
    node --version && \
    yarn --version && \
    . /app/.venv/bin/activate && \
    python --version && \
    pip list | grep -E "solana|solders|anchorpy" && \
    echo "Verificación completa: entorno instalado correctamente."

# Directorio de trabajo para proyectos
WORKDIR /app

# Configurar entrypoint
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["/bin/bash"]