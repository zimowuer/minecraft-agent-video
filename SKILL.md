---
name: minecraft-agent-video
display_name: "MC动画智能体引擎"
description: "Make Minecraft-style 3D story videos: write shot, camera and acting JSON for a Remotion + three.js voxel engine; renders frame by frame, no game needed."
license: MIT
metadata: {"openclaw": {"emoji": "🎬", "homepage": "https://github.com/zimowuer/minecraft-agent-video"}}
---

# MC动画智能体引擎

Make **Minecraft-style 3D story videos** fully in code. A Remotion + three.js voxel engine is bundled at `engine/`: blocks, mobs, 120 acting kinds, camera keys, water/lava, particles and a cinematic post chain (N8AO, bloom, night/storm grade, atmosphere fog) are drawn frame by frame — **no Minecraft client runs while rendering**.

`{baseDir}` = the folder containing this SKILL.md. OpenClaw substitutes it automatically; elsewhere, resolve it as this skill's own directory.

## Use this skill when

- The user wants a Minecraft / 我的世界 / voxel-style 3D animated story, short, trailer or single shot.
- The user asks for camera language, staging, acting or rendering of an MC-style scene.
- 中文触发：用户说“做一条 MC / 我的世界 风格动画、短片、预告”“用体素引擎做 3D 故事片”“帮我写镜头/动作并渲染出来”。

## Non-negotiables

- **Requirements**: Node ≥ 20 (package.json declares 24; Node 22.24 is tested OK), Python 3.10+, `ffmpeg` + `ffprobe`, Pillow + numpy.
- **No GPU?** `export REMOTION_GL=swangle` (software WebGL). With a GPU keep the default `angle`.
- **Windows (Git Bash)**: `python3` may be the Microsoft Store stub — use a real Python (e.g. `python` or a `python3` shim). `scripts/smoke_test.sh` keeps GPU `angle` on Windows; if Remotion's Chrome Headless Shell download fails (`ECONNRESET`), rerun with `--browser "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"` (or your Chrome path). If a `swangle` render times out, set `REMOTION_GL=angle`.
- **Textures are never shipped** (Mojang assets). Extract from the user's own Minecraft Java Edition jar:
  `python3 -I {baseDir}/engine/tools/mc_extract.py --jar <path/to/1.21.5.jar>` → `{baseDir}/engine/mc-assets/`.
  Never commit or share `mc-assets/`, `public/mc-preview/`, `*.png`, `*.ogg`, `*.mp4`.
- **Read `references/engine-api.md` instead of grepping `engine/src/`.** Query one item at a time with `mcq.py keys <field>` / `mcq.py acts <kind>`.
- **Keep generated work** under `{baseDir}/engine/projects/<slug>/` and `{baseDir}/engine/out/` (both git-ignored).

## First-run setup (once per machine)

```bash
bash {baseDir}/scripts/setup.sh        # checks tools, pip Pillow+numpy, npm ci in engine/
bash {baseDir}/scripts/smoke_test.sh   # asset-free 6 s WebGL + caption render test (180 frames, 720x1280@30)
```

Manual equivalent:

```bash
cd {baseDir}/engine
npm ci --ignore-scripts --no-audit --no-fund
python3 -m pip install Pillow numpy
export REMOTION_GL=swangle             # only when there is no GPU
python3 demo/render_test.py --output out/beacon-test
```

Verified baseline (2 vCPU, 4 GB RAM, no GPU): first full run ≈ 2 min including the 102 MB Chrome Headless Shell download; 180 frames at 720×1280@30 ≈ 0.4 s/frame.

## What the engine gives you (already encapsulated)

- **Acting — 120 act kinds** for players/mobs: `tap wave talk point headDrop nod doubleTake shrug lift reach pose punch place knock press idea frame hipsHands armsCrossed headGrab panicJump wipeBrow brushShoulder thumbsUp lookCam sit sigh fallBack hit bump giveUp spawn hurt poof glowing tag captain phase aim charge fire swing cast cross bite stun roar hold drink block clank bell totem throw bed sitUp jumpOut wool shear curl kick wriggle fists sneeze scream armsUp carry careTap stomp tumble peek mine windup rise windmill fall tuck lean snap far ghost strobe flap wings peck peckLunge land patChest lookHands footTest shuffle twitch pump palms bounce sitTap lookUp fist attack fpDown drag climb scramble hang balance crouchRun backWalk kneel sniff brushSand ride charged swordUp potion potionThrow present headShake handsBehindBack perch blink`
- **Camera** — per-shot `cam` keys `[{f, pos, look, fov, ease, cut?}]`, `shake`, `dissolve`, plus 20 documented moves: hold, drift, push, pull, orbit, arc, pan, whip, tilt, rise, drop, crane, truck, track, reveal, zoom, crash, punch, dolly_zoom, handheld (see `references/cinematography.md`).
- **Shots / FX — 57 `ShotDirection` fields**: sky & moon & stars, mist, rim light, veil, dream, day-night `cycle`, `dig`, `bursts`, `waves`, `pours`, `doors`, `buttons`, `outlines`, `shatter`, `rumble`, `speedlines`, `glints`, `impacts`, first-person `pov`, `actionBar`, `blockfx`, `held` items and more (`references/engine-api.md`).
- **Sets** — `<name>.voxel.json`: palette + ops (`fill`, `hollow`, `walls`, `block`, `replace`), sky, mobs, props, named cameras. Staged to `public/mc-preview/<story>/<set>/`.
- **Creatures** — player (custom 64×64 skins), villager, chicken, phantom, armor, crowd; custom skins optional.
- **Look** — `McPost.tsx`: N8AO ambient occlusion, bloom on glowing eyes/moon/lanterns, night & storm colour grade (S-curve, vignette), atmosphere fog; lens blur and grain exist but are OFF by default. Post toggles are overridable per render via `inputProps.post`.
- **Gates** — staging gate checks camera-in-block, clipping, floating feet, head cuts and Shorts safe zone numerically (`scripts/mccheck/mcq.py gate`); word-synced captions pipeline (`scripts/captions.py`: green-screen, alpha, preview).

## Workflow (director loop)

0. Read `references/rules.md` (hard limits + SCRIPT.md format) and `references/cinematography.md` (camera language). Skim `references/engine-api.md`; open it by heading.
1. **Script & VO** — lock the script in beats (`B01 | ...`). Video length = VO length. Word timings: `audio/words.json` = `[{"w","s","e"}, ...]`.
2. **Plan + direction** — `plan.json`: shots with `startFrame`, `frames`, `set` (30 fps). `direction.json`: per-shot `cam`, `mobs`/`cast` path keys (`{f, at, facing, look?, hidden?, scale?, ease}`), `acts`, FX. Put both under `{baseDir}/engine/public/mc-preview/<story>/<short>/`.
3. **Build the set** —
   ```bash
   cd {baseDir}/engine
   npm run mc -- mc-validate sets/<name>.voxel.json
   npm run mc -- mc-stage sets/<name>.voxel.json --out public/mc-preview/<story>/<name>
   ```
4. **Register a composition** — add `<Composition id="..." component={McShort} ...>` in `engine/src/Root.tsx` (copy the `McDemo` line), reading `base: "<story>/<short>"` from `public/`.
5. **Gate before every still** —
   ```bash
   python3 scripts/mccheck/mcq.py gate <story>/short <shotIds> -v
   python3 scripts/mccheck/mcq.py keys <field>     # one direction field's docs
   python3 scripts/mccheck/mcq.py acts <kind>      # one act's fields
   python3 scripts/mccheck/mcq.py words <story>/short <frame>   # what the VO says at a frame
   ```
   Fix every FAIL, or tag it intentionally (`exit`, `airborne`, `backstep`, `block_ecu`, `wide`, `ignore`).
6. **Preview → draft → final** —
   ```bash
   npx remotion still src/index.ts <CompId> out/still.png --frame=<f>
   npx remotion render src/index.ts <CompId> out/draft.mp4
   node scripts/mcshort/render_final.mjs <slug> "<Upload Title>"   # 2K 60 fps, chunked, resumable
   ```
7. **Captions** (optional) —
   ```bash
   python3 {baseDir}/scripts/captions.py words.json <outdir> --w 1440 --h 2560 --fps 60 --preview <final.mp4>
   ```

### Full project toolchain (multi-shot shorts)

`engine/scripts/mcshort/` keeps one story in `projects/<slug>/` (`SCRIPT.md`, `SHOTLIST.md`, `sets/*.voxel.json`, `anim/`, `audio/vo.wav` + `audio/words.json`) and builds it with:

| Step | Command (run in `engine/`) |
|---|---|
| New project from SHOTLIST.md | `python3 scripts/mcshort/new_project.py <slug>` |
| Shotlist timing check | `python3 scripts/mcshort/check_shotlist.py <slug>` |
| Sets: staged vs source, stale check | `python3 scripts/mccheck/sets.py <slug>` |
| Blocking from `anim/autokey.json` | `python3 scripts/mcshort/autokey.py <slug> [sids]` |
| Build sections (+ gate) | `python3 scripts/mcshort/build.py <slug> [2,3] [--base key-2]` |
| Key stills + contact sheet | `python3 scripts/mcshort/keys.py frames <slug> <base>` then `node scripts/mcshort/render_key.mjs <slug> <base>` then `keys.py sheet <slug> <base>` |
| SFX from `audio/SOUND_PLAN.md` cues | `python3 scripts/mcsound/cues.py <slug> --check` then without `--check` |
| Final 2K 60 fps, shot-aligned chunks | `node scripts/mcshort/render_final.mjs <slug> "<Upload Title>"` |
| Regenerate API reference | `python3 scripts/mcshort/catalog.py` → `references/engine-api.md` |

The original stage-by-stage director playbook (S0–S8, Claude Code sub-agents) is preserved at `references/director-playbook.id.md` and `references/agents/`; use it as a checklist, but OpenClaw runs it in one session.

## Minimal asset-free example

```bash
cd {baseDir}/engine && python3 demo/render_test.py --output out/beacon-test
```

Renders `film.mp4`, `captions_green.mp4`, `captions_preview.mp4` (180 frames, 720×1280@30, with audio) — no Minecraft install needed. `demo/build_demo.py` is a complete small example of set → stage → plan → direction → composition, and needs textures (`mc-assets/`).

## Performance & stability notes

- 2 vCPU / no GPU (`swangle`): 720×1280@30, 180 frames ≈ 1 min. 2K = 4× pixels → draft at 1080×1920@30, do 2K 60 fps overnight in chunks.
- GPU ANGLE is about 20× faster than software GL (engine README). `render_final.mjs` splits at shot boundaries, retries failed chunks, resumes finished ones, default `--conc 2`.
- Never do one single 2K pass (WebGL context can be lost at set switches).
- Do not render key stills while `captions.py` runs (memory).
- If frames are all black after changing dependencies: pin `@react-three/postprocessing` 3.0.4 and `n8ao` 1.10.3 (engine README).
- Chrome: Remotion downloads its own headless shell on first render; or set `CHROME_PATH`.

## References & files

- `references/cinematography.md` — camera-language & 9:16 composition handbook (Chinese translation); `cinematography.id.md` original.
- `references/rules.md` — hard limits + SCRIPT.md format (Chinese); `rules.id.md` original.
- `references/engine-api.md` — every direction field, 120 act kinds, FX, tools (auto-generated; English).
- `references/gotchas.md` — hard-won traps + mccheck usage.
- `references/director-playbook.id.md` — full original director workflow; `references/agents/` — original builder/keyer/sound/QA prompts; `references/voice.id.md` — VO style.
- `scripts/captions.py`, `scripts/setup.sh`, `scripts/smoke_test.sh`.
- `engine/` — bundled engine (see `engine/README.md`; MIT).

## Credits

Converted for OpenClaw + 豆包工作 from [`fahniazz/claude-shorts-skills`](https://github.com/fahniazz/claude-shorts-skills) (MIT, snapshot 2026-12-22, commit `63b9d9f`). Engine, docs and act vocabulary remain the upstream authors' work; this package restructures them into a single self-contained skill.
