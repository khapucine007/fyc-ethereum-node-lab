#!/usr/bin/env bash
set -euo pipefail

echo "=== 1. Chain ID (Geth JSON-RPC :8545) ==="
curl -s -X POST http://127.0.0.1:8545 \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_chainId","params":[],"id":1}'
echo -e "\n"

echo "=== 2. Numéro de bloc actuel (hexa) ==="
HEX_BLOCK=$(curl -s -X POST http://127.0.0.1:8545 \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":2}' | grep -oE '0x[0-9a-fA-F]+')
echo "Hexa    : ${HEX_BLOCK:-aucun}"
[ -n "${HEX_BLOCK:-}" ] && echo "Décimal : $((HEX_BLOCK))"
echo ""

echo "=== 3. État de synchronisation (Lighthouse Beacon API :5052) ==="
curl -s http://127.0.0.1:5052/eth/v1/node/syncing
echo -e "\n"