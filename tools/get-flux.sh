#!/usr/bin/env bash
# Clones the flux engine (separate repository, Apache 2.0) at the version this repository is tested with.
#
#   bash tools/get-flux.sh            # into vendor/flux
#   bash tools/get-flux.sh <folder>   # elsewhere (then set FLUX_HOME to that folder)
set -euo pipefail
FLUX_REF="1ae22aad882a2c37b160055bb3448908d913dd4a"   # keep in step with .github/workflows/tests.yml
DEST="${1:-$(cd "$(dirname "$0")/.." && pwd)/vendor/flux}"
if [ ! -d "$DEST/.git" ]; then
  git clone --quiet https://github.com/anthohunt/flux "$DEST"
fi
git -C "$DEST" fetch --quiet origin "$FLUX_REF" 2>/dev/null || true
git -C "$DEST" checkout --quiet "$FLUX_REF"
echo "flux $FLUX_REF in $DEST"
