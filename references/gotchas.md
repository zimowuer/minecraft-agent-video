# GOTCHAS & mccheck guide (merged from engine docs)

## Gotchas (hand-kept in scripts/mcshort/GOTCHAS.md; catalog.py appends it; keep it under 30 lines)
Each line cost a redo in a real short. Add a line when a keyer or builder loses time on something; delete one when the code fixes it.
- Figure ids: use hyphens (`kid-1`), never spaces or dots.
- Valid eases only: linear, inOut, cubicOut, expoOut, backOut, expoIn. Anything else fails the gate.
- Kid size goes in `sizes` (or autokey cast `h` / `baby`), not `scale`; the gate measures babies as 1.8 m tall unless `baby` is set.
- A camera left as `_todo` in autokey.json is a placeholder: the shot is not keyed until you replace it.
- One layer of snow raises the ground: feet stand at y + 0.125 there (`mcq ground` gives the real top).
- A `hold` act with `item` hides the held prop for its length; held props are right hand only.
- A POV (first-person) item needs its texture in PLAYER_ITEM_TEX or it renders as a blank hand.
- Cutaway shots (underground, inside walls) need per-shot `atmo {"under":0,"density":0.012}` or the fog washes them out.
- Read FX.md by heading (`grep -n '^#'`, then `sed -n`); never the whole file.
- 2K final renders lose the WebGL context at a set switch: render in chunks that start at shot boundaries
  (`render_final.mjs` does it; never one 2K pass).
- Do not render key stills while captions.py runs: both together run out of memory.
- Acts that hide the face: `fists`, `hold` of an upright long item (sword), `drink` (arm over the mouth). On a line
  where the face must read, use `pose` / `potion` (a shake at the hip) or turn the figure (proof run _sbtest).
- Bolt `flash: 0` drops only the white frames; the flicker light (`glow`, default 6 f) still lifts the scene: add
  `glow: 0` for a dark strike, `flash` 0.3-0.45 for a soft one. Bolt fields: f, to, from, seed, flash, glow, shake.
- Wave `style: "fizz"` leaves the new block glowing orange (lava cooling): for a colour change (copper ageing, paint)
  use "cut" or "pop".
- Camera keys are smoothed between keys: a long move with few keys drifts off its path and misses a mid key. Key
  every 4-6 f where the camera must thread a gap or land on a key exactly.
- FX fields (booms, bolts, waves, chickHud, reach ...): `mcq keys <field>` lists every sub-field with its doc (fixed
  2026-12-02; before, .tsx specs showed none). Frame offsets: `"@hole-4"` = 4 f before "hole".
- Extras that a pull back passes behind walls: tag `occluded:<id>@a-b` (no BLOCKED WARN). The gate already skips
  figures mostly off frame, far specks and extras > 20 m behind blocks; what WARNs is left is worth a look.

---

# mccheck: keying toolkit for Minecraft-mode shorts (2026-11-25)

Two command-line tools that answer keying questions in a few lines instead of grep/cat of `src/`, dumps of
`direction.json` or a rendered still. They exist to cut keying-agent tokens: in mc-raid most agent calls were
lookups, and each one re-read a context of up to ~229k tokens.

| tool | what |
|---|---|
| `gate.py` | the staging gate: camera, collisions, ground, framing and occlusion checked numerically on every shot, ~7 s for a 40-shot short. Rules and tags: `check/README.md` |
| `mcq.py` | one-question queries: words at shot frames, a shot's keys, what is on screen at a frame, a set's bounds, the ground at a point, the direction.json fields and acts |
| `check/` | the gate's modules (`motion.py` = direction.ts ports, `world.py` = occupancy grid, `probe.py`) and `plant_test.py` |

```
python scripts/mccheck/mcq.py                         usage
python scripts/mccheck/mcq.py words  mc-raid/short 12
python scripts/mccheck/mcq.py at     mc-raid/short 12 0,20,40
python scripts/mccheck/mcq.py keys   flows
python scripts/mccheck/mcq.py gate   mc-raid/short 12,13 -v
python scripts/mccheck/check/plant_test.py            must print ALL PLANTED CASES BEHAVE
```

## Workflow for a keying agent
1. Before keying a shot: `mcq words` (what the line says, when) and `mcq shot` (what is already keyed).
2. Need a field or act name: `mcq keys` / `mcq acts`, not the renderer source.
3. Need a position: `mcq set`, `mcq ground`, `mcq probe`; to check a frame: `mcq at`.
4. After each edit: `mcq gate <base> <sids>`. Fix every FAIL or tag it as intended (`exit`, `airborne`,
   `backstep`, `block_ecu`, `wide`, `ignore`), with the reason in the shot notes.
5. Only a clean gate earns a still render. Render contact boards (several frames per image), at most 3 passes
   per shot; the still is for look and acting, the gate already proved placement.

## Changing the gate
After any change to `gate.py` or `check/`, run `check/plant_test.py`. Add a planted case for each new rule or
exception (P10t-P12t were added with the 2026-11-25 exceptions). Baselines 2026-11-25: tapper 0 FAIL,
mc-cobblegen 2, mc-bunker 10, mc-raid 29 (head cuts on fast moves, FACING nits, and two intended shots that
need tags).
