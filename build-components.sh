#!/usr/bin/env bash
set -euo pipefail

# Rebuild the pre-bundled demo components (config/dist/backlit-demo-components.js).
# Requires node_modules with `lit` resolvable from config/components/
# (e.g. `npm install lit` in this repo or a symlinked node_modules).
cd "$(dirname "$0")/config/components"
npx esbuild --bundle entry.js --format=esm --platform=node --conditions=node \
  --outfile=../dist/backlit-demo-components.js
