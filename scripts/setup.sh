#!/usr/bin/env bash
# One-time bootstrap for the bundled Minecraft engine (see ../SKILL.md).
# Usage: bash {baseDir}/scripts/setup.sh
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENGINE="$HERE/engine"

missing=0
for bin in node npm python3 ffmpeg ffprobe; do
  if ! command -v "$bin" >/dev/null 2>&1; then
    echo "MISSING: $bin" >&2
    missing=1
  fi
done
if [ "$missing" -ne 0 ]; then
  echo "Install the missing tools first (Node >= 20, Python >= 3.10, FFmpeg with ffprobe)." >&2
  exit 1
fi

node -e 'const m=+process.versions.node.split(".")[0]; if (m < 20) { console.error("Node >= 20 required, found "+process.version); process.exit(1); }'
fc-list :lang=zh >/dev/null 2>&1 || echo "NOTE: no Chinese fonts found; captions with Chinese text need one (e.g. Noto Sans CJK)." >&2

if ! python3 -c "import PIL, numpy" >/dev/null 2>&1; then
  echo "Installing Pillow + numpy ..."
  python3 -m pip install --quiet Pillow numpy || python3 -m pip install --quiet --user Pillow numpy
fi

cd "$ENGINE"
if [ ! -d node_modules ]; then
  echo "Installing engine dependencies (npm ci, ~1-2 min, ~325 MB) ..."
  npm ci --ignore-scripts --no-audit --no-fund
fi

if [ -z "${REMOTION_GL:-}" ]; then
  if [ -d /dev/dri ]; then
    echo "GPU device found: default Remotion GL (angle) will be used."
  else
    echo "No GPU device: export REMOTION_GL=swangle before rendering (software GL)."
  fi
fi

echo "Engine ready: $ENGINE"
echo "Next: bash \"$HERE/scripts/smoke_test.sh\"  (asset-free 6 s render test)"
