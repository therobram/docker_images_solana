#!/bin/bash
set -euo pipefail

# Activar entorno Python
source ${VIRTUAL_ENV}/bin/activate

# Verificar componentes críticos
echo "=================================================="
echo "🚀 Entorno Solana Verificado"
echo "=================================================="
echo "🔧 Versiones clave:"
echo "  Rust:       $(rustc --version)"
echo "  Solana CLI: $(solana --version)"
echo "  Anchor:     $(anchor --version)"
echo "  Node.js:    $(node --version)"
echo "  Yarn:       $(yarn --version)"
echo "  Python:     $(python --version)"
echo "  Solana-py:  $(pip show solana | grep Version)"
echo "  Solder:     $(pip show solders | grep Version)"
echo "  AnchorPy:   $(pip show anchorpy | grep Version)"
echo "=================================================="
echo "📚 Directorios disponibles:"
echo "  /app/programs → Programas Solana"
echo "  /app/tests → Tests de contratos"
echo "  /app/scripts → Scripts de despliegue"
echo "=================================================="

exec "$@"