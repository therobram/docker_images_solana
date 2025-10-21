#!/bin/bash
set -e

# Configurar red de Solana
solana config set --url ${SOLANA_NETWORK}

# Generar keypair si no existe
if [ ! -f /root/.config/solana/id.json ]; then
    echo "Generating new keypair..."
    solana-keygen new --no-bip39-passphrase --force
fi

# Mostrar información de la cuenta
echo "Network: $(solana config get | grep 'RPC URL')"
echo "Wallet: $(solana address)"

exec "$@"