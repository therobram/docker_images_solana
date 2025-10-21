#!/bin/bash
set -e

# Activar virtual env
source /opt/venv/bin/activate

# Imprimir versiones
echo "=================================================="
echo "🚀 Entorno de desarrollo Solana listo"
echo "=================================================="
echo "📋 Versiones instaladas:"
echo "  • Rust:       $(rustc --version)"
echo "  • Solana CLI: $(solana --version)"
echo "  • Anchor:     $(anchor --version)"
echo "  • Node.js:    $(node --version)"
echo "  • Yarn:       $(yarn --version)"
echo "  • Python:     $(python --version)"
echo "  • solana-py:  $(pip show solana | grep Version)"
echo "  • solders:    $(pip show solders | grep Version)"
echo "  • anchorpy:   $(pip show anchorpy | grep Version)"
echo "=================================================="

echo "Iniciando shell..."
exec "${@:-bash}"
