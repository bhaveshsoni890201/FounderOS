#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
root=$PWD
scratch=$(mktemp -d "$root/.build.XXXXXXXX")
trap 'rm -rf "$scratch"' EXIT
cp demo.js bundle.mjs check.mjs "$scratch/"
cd "$scratch"
curl -fsSL --retry 2 https://codeload.github.com/bhaveshsoni890201/FounderOS/tar.gz/485a5e4f084f87c24218d963ce0e0cbad8c373cb | tar xz --strip-components=1 --wildcards '*/web/*' '*/contracts/*' '*/desktop/backend-go/internal/founderos/modules/manifests/*' '*/desktop/backend-go/internal/founderos/cintel/testdata/worlds/*' '*/desktop/backend-go/internal/founderos/contentlab/testdata/shells/*' '*/LICENSE' '*/NOTICE' '*/THIRD_PARTY_NOTICES.md'
cd web
npm ci --no-audit --no-fund
cp ../demo.js ../bundle.mjs .
node bundle.mjs
node ../check.mjs
sed -i 's|<head>|<head><script src="/demo.js"></script>|' index.html
sed -i 's/void registerServiceWorker();/\/\/ Demo skips registration/' src/main.tsx
VITE_FOS_API_URL=https://demo.invalid npx vite build
mkdir -p dist/tests/fixtures/studio
find tests/fixtures/studio -maxdepth 1 -name '*.png' -exec cp {} dist/tests/fixtures/studio/ \;
cp ../LICENSE ../NOTICE ../THIRD_PARTY_NOTICES.md dist/
grep -Fq 'src="/demo.js"' dist/index.html
test -s dist/demo.js
# Replace only the previous generated output, after the new build succeeds.
if [[ -e "$root/dist" ]]; then mv "$root/dist" "$scratch/previous"; fi
mv dist "$root/dist"
