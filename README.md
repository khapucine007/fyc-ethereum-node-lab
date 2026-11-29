# FYC ESGI — Lab Nœud Ethereum PoS (Séquence 4.2)

Environnement conteneurisé complet d'un nœud Ethereum Proof-of-Stake (architecture post-Merge) en mode **Devnet local**, conçu pour le TP de déploiement (S4.2) et les audits de sécurité (S4.3 / S4.4).

## Architecture déployée

| Service | Image | Rôle | Port exposé (hôte) |
| :--- | :--- | :--- | :--- |
| `geth` | `ethereum/client-go:v1.14.12` | Execution Client (EVM, état, JSON-RPC, Engine API `:8551`) | `127.0.0.1:8545` |
| `lighthouse-bn` | `sigp/lighthouse:v6.0.1` | Consensus Client / Beacon Node (Fork-choice, Beacon API) | `127.0.0.1:5052` |
| `lighthouse-vc` | `sigp/lighthouse:v6.0.1` | Validator Client local (4 validateurs, 1 bloc / 12 s) | Aucun |

* **Chain ID :** `32382` (`0x7e7e`)
* **Authentification EL ↔ CL :** Secret partagé `./secrets/jwt.hex` (32 octets) sur l'Engine API (`http://geth:8551`).
* **Empreinte locale :** < 1 Go de disque, ~1,5 Go de RAM, opérationnel en ~15 secondes.

## Pré-requis

* Docker & Docker Compose (`docker compose version`)
* `openssl` et `curl`

## Démarrage rapide

```bash
# 1. Initialiser le Devnet (secret JWT, genèse EL/CL synchronisée, clés validateurs, geth init)
./scripts/init-devnet.sh

# 2. Démarrer la stack
docker compose up -d

# 3. Vérifier l'état des conteneurs (attendre ~15 s après le démarrage)
docker compose ps

# 4. Interroger le nœud via JSON-RPC (:8545) et Beacon API (:5052)
./scripts/test-rpc.sh