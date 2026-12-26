#!/usr/bin/env bash
# Asset-free smoke test: 180 frames at 720x1280@30 + captions, no Minecraft textures needed.
# Usage: bash {baseDir}/scripts/smoke_test.sh
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENGINE="$HERE/engine"
cd "$ENGINE"

if [ ! -d node_modules ]; then
  bash "$HERE/scripts/setup.sh"
fi
if [ -z "${REMOTION_GL:-}" ] && [ ! -d /dev/dri ]; then
  export REMOTION_GL=swangle
fi

OUT="out/beacon-$(date +%Y%m%d-%H%M%S)"
python3 demo/render_test.py --output "$OUT" "$@"
echo
echo "Smoke test passed. Outputs:"
ls -lh "$OUT/film.mp4" "$OUT/captions_preview.mp4"
