#!/usr/bin/env bash
set -euo pipefail

# Empêche Git Bash (Windows/MSYS2) de réécrire les chemins de volumes Docker (/data, /config...)
export MSYS_NO_PATHCONV=1

echo "[1/5] Nettoyage et création des répertoires..."
docker run --rm -v "$(pwd):/workspace" alpine sh -c "rm -rf /workspace/data /workspace/secrets /workspace/generated"
mkdir -p ./data/geth ./data/lighthouse-bn ./data/lighthouse-vc ./secrets ./generated

echo "[2/5] Génération du secret JWT partagé (32 octets hex)..."
openssl rand -hex 32 | tr -d "\n" > ./secrets/jwt.hex
chmod 600 ./secrets/jwt.hex

echo "[3/5] Génération de la genèse PoS synchronisée (EL + CL)..."
docker run --rm \
  -v "$(pwd)/generated:/data" \
  -v "$(pwd)/config/values.env:/config/values.env:ro" \
  ethpandaops/ethereum-genesis-generator:master all

# Compatibilité Lighthouse v6 (patch exécuté via Docker pour éviter les soucis de droits root sur Linux)
docker run --rm \
  -v "$(pwd)/generated/metadata:/metadata" \
  alpine sh -c "grep -q '^SECONDS_PER_SLOT:' /metadata/config.yaml || echo 'SECONDS_PER_SLOT: 12' >> /metadata/config.yaml"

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