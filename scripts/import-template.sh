#!/usr/bin/env bash
# Importe le template Zabbix du dossier zabbix/templates via l'API Zabbix 7.0.
#
# STATUT : NON TESTE. Validez sur une instance de test avant usage.
# Prerequis : curl, jq ; fichier secrets.env renseigne a la racine du depot.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$ROOT/zabbix/templates/zbx_export_templates.yaml"

if [ ! -f "$ROOT/secrets.env" ]; then
  echo "secrets.env introuvable. Copiez secrets.example.env en secrets.env." >&2
  exit 1
fi
set -a
# shellcheck disable=SC1091
source "$ROOT/secrets.env"
set +a

API="${ZABBIX_API_URL:-http://127.0.0.1/zabbix/api_jsonrpc.php}"

# 1. Connexion : recuperation du token
TOKEN=$(curl -s -H 'Content-Type: application/json-rpc' \
  -d "$(jq -n --arg u "$ZABBIX_ADMIN_USER" --arg p "$ZABBIX_ADMIN_PASSWORD" \
        '{jsonrpc:"2.0", method:"user.login", params:{username:$u, password:$p}, id:1}')" \
  "$API" | jq -r '.result // empty')

if [ -z "$TOKEN" ]; then
  echo "Echec de connexion : verifiez ZABBIX_API_URL et les identifiants dans secrets.env." >&2
  exit 1
fi

# 2. Import du template (creation et mise a jour)
curl -s -H 'Content-Type: application/json-rpc' \
  -d "$(jq -n --arg src "$(cat "$FILE")" --arg t "$TOKEN" '{
        jsonrpc: "2.0",
        method: "configuration.import",
        params: {
          format: "yaml",
          source: $src,
          rules: {
            template_groups: {createMissing: true},
            templates: {createMissing: true, updateExisting: true}
          }
        },
        auth: $t,
        id: 2
      }')" \
  "$API" | jq .

# 3. Deconnexion
curl -s -H 'Content-Type: application/json-rpc' \
  -d "$(jq -n --arg t "$TOKEN" '{jsonrpc:"2.0", method:"user.logout", params:[], auth:$t, id:3}')" \
  "$API" > /dev/null
