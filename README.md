# minecraft-agent-video — MC动画智能体引擎

A self-contained **OpenClaw / 豆包工作** skill for making Minecraft-style 3D story videos with an AI agent. It bundles the [`engines/minecraft`](https://github.com/fahniazz/claude-shorts-skills) Remotion + three.js voxel engine: 120 encapsulated acting kinds, camera keys, 57 shot/FX fields, voxel sets, post-processing (N8AO / bloom / night grade) and a numeric staging gate. Rendering is pure code — **no Minecraft client runs**.

## Install

**OpenClaw** (git install, SKILL.md at repo root):

```bash
openclaw skills install git:zimowuer/minecraft-agent-video@main
openclaw skills list          # the skill appears as minecraft-agent-video
openclaw skills check         # inventory / readiness / visibility
```

**豆包工作**：把本仓库放到 `workspace/.user_skills/minecraft-agent-video/`（或直接使用已安装的副本），技能列表会显示为「MC动画智能体引擎」。

## First run

```bash
bash scripts/setup.sh        # checks Node/Python/FFmpeg, pip Pillow+numpy, npm ci
bash scripts/smoke_test.sh   # asset-free 6 s render test (180 frames, 720x1280@30, captions)
```

- Node ≥ 20 (package declares 24; 22.24 tested), Python 3.10+, FFmpeg + ffprobe.
- No GPU → `export REMOTION_GL=swangle`.
- Minecraft textures are **not** included (Mojang assets). Extract from your own game jar:
  `python3 -I engine/tools/mc_extract.py --jar <path/to/1.21.5.jar>` → `engine/mc-assets/`.

### Windows notes (Git Bash)

- Run `scripts/setup.sh` / `scripts/smoke_test.sh` from **Git Bash**. If `python3` resolves to the Microsoft Store stub, use a real Python (or put a `python3` shim on PATH).
- `smoke_test.sh` forces `swangle` only on Linux hosts without `/dev/dri`; on Windows the GPU default (`angle`) is kept. If a `swangle` render times out, set `REMOTION_GL=angle`.
- If Remotion's Chrome Headless Shell download fails (`ECONNRESET` on `remotion.media`), point Remotion at a local browser:
  `bash scripts/smoke_test.sh --browser "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"`
- `ffmpeg` installed via `winget install Gyan.FFmpeg` lands in the user PATH — open a new terminal before running `setup.sh`.

## What is inside

| Path | What |
|---|---|
| `SKILL.md` | Agent entry point: workflow, encapsulated feature list, commands |
| `engine/` | The bundled Remotion + three.js Minecraft engine (`src/`, `scripts/mcshort`, `scripts/mccheck`, `demo/`, `tools/`) |
| `references/cinematography.md` | Camera-language & 9:16 composition handbook (Chinese; original `cinematography.id.md`) |
| `references/rules.md` | Hard limits + SCRIPT.md format (Chinese; original `rules.id.md`) |
| `references/engine-api.md` | Auto-generated catalogue: direction fields, 120 act kinds, FX, tools |
| `references/gotchas.md` | Known traps + mccheck guide |
| `references/director-playbook.id.md`, `references/agents/` | Original upstream director workflow & sub-agent prompts |
| `scripts/captions.py` | Word-synced captions (green-screen / alpha / preview) |
| `scripts/setup.sh`, `scripts/smoke_test.sh` | Bootstrap & smoke test |

## Credits & license

MIT. Converted from [`fahniazz/claude-shorts-skills`](https://github.com/fahniazz/claude-shorts-skills) (snapshot 2026-12-22, commit `63b9d9f`). The engine, docs and act vocabulary are the upstream authors' work; this repository restructures them into one installable skill. Minecraft textures and sounds belong to Mojang and are never included.
