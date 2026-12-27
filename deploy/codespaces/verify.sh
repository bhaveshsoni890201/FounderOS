#!/usr/bin/env bash
# Read-only checks through the same proxy used by the forwarded port.
set -euo pipefail
origin=http://127.0.0.1:8787
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fetch() {
  echo "Checking $1"
  local code
  local -a headers=()
  if [[ $1 == /assets/* ]]; then
    headers=(-H "Origin: https://localhost:8787" -H "Sec-Fetch-Site: same-origin")
  fi
  code=$(curl --noproxy '*' --silent --show-error --compressed --max-time 30 \
    "${headers[@]}" --output "$tmp/$2" --write-out '%{http_code}' "$origin$1")
  [[ $code == 200 ]] || { echo "Unexpected HTTP $code" >&2; exit 1; }
}
fetch /health health
grep -Eq '"status"[[:space:]]*:[[:space:]]*"healthy"' "$tmp/health"
fetch /api/v1/auth/config auth
grep -Eq '"sign_in"[[:space:]]*:[[:space:]]*true' "$tmp/auth"
fetch /login login
grep -Fq 'name="fos-api" content="same-origin"' "$tmp/login"
for ext in js css; do
  asset=$(grep -Eo "/assets/index-[A-Za-z0-9_-]+[.]$ext" "$tmp/login" | head -n 1)
  fetch "$asset" "$ext"
  [[ -s "$tmp/$ext" ]] && ! grep -qi '<!doctype html' "$tmp/$ext" || {
    echo "Missing $ext bundle or HTML fallback" >&2
    exit 1
  }
done
