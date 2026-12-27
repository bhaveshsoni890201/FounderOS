#!/usr/bin/env bash
set -euo pipefail
umask 077
cd "$(dirname "$0")/../.."
[[ ${CODESPACES:-} == true && ${CODESPACE_NAME:-} =~ ^[a-z0-9-]+$ ]] || { echo "Use a GitHub Codespace."; exit 2; }
domain="$CODESPACE_NAME-8787.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}"
[[ "$domain" == *.app.github.dev ]] || exit 2
dir="/workspaces/.founderos-$CODESPACE_NAME"
mkdir -p "$dir"
chmod 700 "$dir"
exec 9>"$dir/start.lock"
flock -n 9 || { echo "Setup already running"; exit 1; }
exec > >(tee -a "$dir/setup.log") 2>&1
trap 'echo "Setup stopped at line $LINENO. Fix the error and rerun bash deploy/codespaces/start.sh"' ERR
export FOS_ENV_FILE="$dir/server.env"
if [[ ! -e "$FOS_ENV_FILE" ]]; then
  key(){ openssl rand -hex 32; }
  redis=$(key)
  tmp=$(mktemp "$dir/init.XXXXXX")
  cat > "$tmp" <<EOF
FOS_DOMAIN=$domain
FOS_TLS=internal
BASE_URL=https://$domain
APP_URL=https://$domain
FOUNDEROS_API_URL=https://$domain
FOS_WORKER_PUBLIC_URL=https://$domain
ALLOWED_ORIGINS=https://$domain
SECRET_KEY=$(key)
TOKEN_ENCRYPTION_KEY=$(openssl rand -base64 32)
REDIS_KEY_HMAC_SECRET=$(key)
INTERNAL_API_SECRET=$(key)
WEBHOOK_SIGNING_SECRET=$(openssl rand -hex 16)
POSTGRES_PASSWORD=$(key)
MIGRATE_DATABASE_URL=postgres://fos_migrator:$(key)@postgres:5432/founderos?sslmode=disable
DATABASE_URL=postgres://bos_app:$(key)@postgres:5432/founderos?sslmode=disable
FOS_DATABASE_URL=postgres://fos_app:$(key)@postgres:5432/founderos?sslmode=disable
REDIS_PASSWORD=$redis
REDIS_URL=redis://:$redis@redis:6379/0
OPTIMAL_BOOTSTRAP_KEY=oe_$(openssl rand -hex 12)_$(openssl rand -hex 24)
OE_CONNECTOR_KEY=$(key)
FOS_STORAGE=local
FOS_STORAGE_DIR=/media/fos
FOS_SIGNUP=invite
FOS_SIGN_IN=1
FOS_USAGE_SOURCES=off
CONTAINER_MANAGER_ENABLED=false
ENABLE_LOCAL_MODELS=false
EOF
  mv "$tmp" "$FOS_ENV_FILE"
fi
grep -Fxq "FOS_DOMAIN=$domain" "$FOS_ENV_FILE"
stack=(docker compose -p founder-private --env-file "$FOS_ENV_FILE" -f deploy/onebox/compose.yml -f deploy/codespaces/override.yml --profile redis)
"${stack[@]}" config -q
if [[ ${1:-} == check ]]; then exit 0; fi
for i in {1..60}; do docker info >/dev/null 2>&1 && break; sleep 2; done
docker info >/dev/null
export COMPOSE_PARALLEL_LIMIT=1
"${stack[@]}" up -d --build --wait --wait-timeout 900
# A config-only change does not recreate the running proxy.
"${stack[@]}" exec -T proxy caddy reload --config - --adapter caddyfile < deploy/codespaces/Caddyfile
bash deploy/codespaces/verify.sh
echo "Ready: https://$domain"
