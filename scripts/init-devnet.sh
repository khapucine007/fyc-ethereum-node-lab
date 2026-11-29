#!/usr/bin/env bash
set -euo pipefail

echo "[1/5] Nettoyage et création des répertoires..."
rm -rf ./data ./secrets ./generated
mkdir -p ./data/geth ./data/lighthouse-bn ./data/lighthouse-vc ./secrets ./generated

echo "[2/5] Génération du secret JWT partagé (32 octets hex)..."
openssl rand -hex 32 | tr -d "\n" > ./secrets/jwt.hex
chmod 600 ./secrets/jwt.hex

echo "[3/5] Génération de la genèse PoS synchronisée (EL + CL)..."
docker run --rm \
  -v "$(pwd)/generated:/data" \
  -v "$(pwd)/config/values.env:/config/values.env:ro" \
  ethpandaops/ethereum-genesis-generator:master all

# Compatibilité Lighthouse v6 (les versions récentes du générateur utilisent SLOT_DURATION_MS)
if ! grep -q '^SECONDS_PER_SLOT:' ./generated/metadata/config.yaml; then
  echo "SECONDS_PER_SLOT: 12" >> ./generated/metadata/config.yaml
fi

echo "[4/5] Génération des keystores validateurs (eth2-val-tools)..."
MNEMONIC=$(grep 'mnemonic:' ./generated/metadata/mnemonics.yaml | head -n1 | sed -E 's/.*mnemonic:[[:space:]]*"([^"]+)".*/\1/')
docker run --rm \
  --entrypoint eth2-val-tools \
  -v "$(pwd)/generated:/data" \
  ethpandaops/ethereum-genesis-generator:master \
  keystores \
  --insecure \
  --out-loc=/data/validator_keys \
  --source-min=0 \
  --source-max=4 \
  --source-mnemonic="$MNEMONIC"

echo "[5/5] Initialisation de la base Geth avec genesis.json..."
docker run --rm \
  -v "$(pwd)/data/geth:/execution-data" \
  -v "$(pwd)/generated/metadata:/config:ro" \
  ethereum/client-go:v1.14.12 \
  --datadir=/execution-data init /config/genesis.json

echo "✅ Devnet initialisé. Lance maintenant : docker compose up -d"