#!/usr/bin/env bash
# Asset-free smoke test: 180 frames at 720x1280@30 + captions, no Minecraft textures needed.
# Usage: bash {baseDir}/scripts/smoke_test.sh
# Windows (Git Bash): if Remotion's Chrome Headless Shell download fails, pass a local browser, e.g.
#   bash scripts/smoke_test.sh --browser "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENGINE="$HERE/engine"
cd "$ENGINE"

if [ ! -d node_modules ]; then
  bash "$HERE/scripts/setup.sh"
fi
# Software WebGL only on Linux hosts without a GPU device node (/dev/dri). Windows/macOS
# shells never have /dev/dri yet usually do have a GPU, so keep Remotion's default (angle).
if [ -z "${REMOTION_GL:-}" ]; then
  case "$(uname -s)" in
    Linux*) if [ ! -d /dev/dri ]; then export REMOTION_GL=swangle; fi ;;
  esac
fi

OUT="out/beacon-$(date +%Y%m%d-%H%M%S)"
python3 demo/render_test.py --output "$OUT" "$@"
echo
echo "Smoke test passed. Outputs:"
ls -lh "$OUT/film.mp4" "$OUT/captions_preview.mp4"
