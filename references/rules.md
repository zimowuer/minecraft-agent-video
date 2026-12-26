# RULES — 硬限制与工作规范（中文译版）

> 译自上游 `RULES.md`（原文为印尼语）。HARD LIMITS 是唯一权威列表，其他文件都引用它，不复述。

## HARD LIMITS（唯一的硬边界列表）

这些边界不因“品味”而破。其余一切（运动、景别、镜头长度、转场）都是 `CINEMATOGRAPHY.md` 里的原则，beat 需要时可以破。

### 技术
1. **脚踩在实心方块上**（花、草、地毯、半砖在脚下 = 穿模）。`mcq ground` 给出真实地面高度。
2. 不能有模型穿进方块，不能有 z-fighting。
3. 相机永远不能进到方块内部。
4. 人物与主体在 Shorts 安全区里：x 4–84 %，y 8–75 %（底部 25 % 是地面、屋顶或天空）。
5. `compose` 条目（see / min / count / open）不允许为了过 gate 而放松——去修相机或走位。
6. 一个镜头只能有一个所有者（section 碰到别的 section 的镜头时 `build.py` 会停）。
7. keyer 不许碰 `src/`。builder 只能**新增**到共享渲染文件里（旧片必须渲染结果不变）。
8. 引擎不在时不要临时搭一个凑合的渲染器（见 R0）：停下来并报告。
9. Mojang 的纹理不许提交、不许分享。
10. 最终 2K 必须分块渲染（`render_final.mjs`），绝不一次跑完。

### 用户决定
11. 画面正好落在词上（`@word` = `words.json` 里该词的帧）。
12. 不许有静止僵住的人物：所有人都要有 idle，包括群众演员。
13. 不要标题卡、日期、地点。
14. 不要景深（McPost 的 lens 默认关）。
15. 光头，除非故事需要头发。
16. 声音：VO 连续不断句；SFX 用 Minecraft 原声或 CC0 录音，不用合成；mix −14 LUFS，true peak ≤ −1 dBTP，音乐在 VO 下做 ducking；stems：`vo / sfx / music / mix_no_music / mix`。
17. 交付：keys 30 fps，final 60 fps；成片文件名 = 上传标题（Windows 安全）；captions green-screen（`captions`，`--fps 60`）必须一起交付。ElevenLabs 或任何付费服务：先征得同意。

### 省成本的工作习惯（导演与所有子代理都适用）
- 不要 grep / 读 `src/`：读 `ENGINE_API.md`；单个字段 `mcq.py keys <field>`，单个 act `mcq.py acts <kind>`。
- 问 `mcq`（`shot | at | words | set | probe | ground | gate`），不要打开大的 JSON（direction、world、plan）。
- 先 gate，后出图。看 contact sheet（`sheet_*.png`、`board_*.png`），不要一张张看 still。
- 长渲染（draft、final、captions）放后台跑（Bash `run_in_background`）。导演不用盯着，读它的最终报告即可。
- 输出要短（`tail`/`grep`）；用 Edit 而不是整文件 Write；不要重复 Read 刚编辑过的文件。
- 上下文已经很大的 agent：写 `STATUS.txt`，让新的 agent 接手（比继续膨胀更便宜）。
- 成本要量出来，不是省出来：`python scripts/mcshort/token_report.py since <phase start>` → 记到 `STATE.md`。

## SCRIPT.md 格式

```
# <工作标题>
WORLD RULE: <一句话>                 （可选，用户给的脚本不需要）
## VOICEOVER
B01 | In this town, EVERYONE is born with a timer above their head.
B02 | ...
## TRANSLATION (ID)                 （可选）
## TITLES                           （可选）
```

- 用户给的脚本：**原样照抄**。只允许在每行前加 beat id `Bxx | `、在上方加段落标题；词句一个字母都不许改，也不评价。
- Claude 自己写的脚本：文风见 `VOICE.md`；只写一次，交给用户看，然后继续。
- 字数与时长估算（`scripts/word_count.mjs`）只报一行，不做阻塞。视频时长 = 锁定后的 VO 时长。

## 原创性（信息，不是 gate）

- `SERIES_LOG.md`：每个 short 用一次脚本记一行。如果情境 + 结果与同格式最近 3 条相似，向用户写一行提醒。没有 FAIL。
- 用参考脚本写作时：`node SKILL/scripts/overlap_check.mjs SCRIPT.md refs/` 只作为信息。禁止照抄句子、反转、角色名或创作者的标志性台词。

## 视觉

- 每个主角使用 `CAST.md` 里的皮肤；第一个特写就要能看出皮肤特征。
- Shorts 用 9:16（1080×1920）。不要出现 Mojang 标志、Minecraft 品牌、真实品牌或他人的 IP/角色。
