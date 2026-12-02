#!/usr/bin/env bash
# Generate all Go and Cloudflare artifacts before checking TypeScript.
set -euo pipefail
cd "$(dirname "$0")"
echo "CampusTrip build v2: generate artifacts before typecheck"
printf "Source revision: "; git rev-parse --short HEAD || true
export GOTOOLCHAIN=auto
go version
GOOS=js GOARCH=wasm go build -o src/eclass.wasm ..
cp "$(go env GOROOT)/lib/wasm/wasm_exec.js" src/wasm_exec.js
# wasm_exec is generated JavaScript with side effects only.
printf 'export {};\n' > src/wasm_exec.d.ts
specbin="$(mktemp)"
trap 'rm -f "$specbin" src/wasm_exec.d.ts' EXIT
go build -o "$specbin" ..
"$specbin" mcp spec > src/tools.json
# A clean CI checkout does not contain the generated runtime declarations.
echo "Generating Cloudflare runtime types"
npx cf workers types
echo "Checking generated TypeScript sources"
npx tsc --noEmit -p tsconfig.json
ls -la src/eclass.wasm
