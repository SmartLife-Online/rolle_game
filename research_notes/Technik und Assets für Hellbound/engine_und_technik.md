# Engine and technical base for Hellbound (state: 6 December 2026)

> **How to read these notes.** Tags mark the kind of evidence: **[Official]** = primary source of the engine/OS vendor, **[Vendor claim]** = a tool maker about its own product, **[Community]** = blogs, guides, experience reports, **[Secondary]** = aggregators such as Wikipedia or price comparisons.
> **Access limits in this session.** Page fetches were blocked for every host except `raw.githubusercontent.com` (godotengine.org, docs.godotengine.org, unity.com, unrealengine.com and all blogs must be allowed in the session's network settings before they can be opened). Godot blog posts, Godot documentation, Microsoft's code-signing documentation and several GitHub READMEs were therefore read **in full from their source repositories**; links point to the published pages. Everything about Unity, Unreal, AI asset tools and community experience comes from **web-search result summaries only (pages not opened)** and is marked "search summary". The session-wide web-search budget ran out after 13 searches; five planned searches could not be run (listed under Gaps).

## 1. State of Godot in December 2026: versions, cadence, what 4.5–4.7 added, what comes next, known 3D weaknesses

### Takeaway
Godot 4.7.2 (18 August 2026) is still the newest stable version on 6 December 2026; Godot 4.8 reached RC 2 on 4 December 2026 and is days to weeks from release. Versions 4.5–4.8 closed most of the gaps that matter for a small 3D melee game (shader baker, Jolt as default, a full IK framework, Direct3D 12 as Windows default, HDR, area lights, trails, contact shadows); the remaining weaknesses reported for Godot 3D concern photorealism, large worlds and thin advanced-3D documentation, not a stylized room-based game.

### Cited Findings
**Versions and dates**
- [Official] Godot 4.5 was released 15 September 2025 — [Godot 4.5 release post](https://godotengine.org/article/godot-4-5-making-dreams-accessible/)
- [Official] Godot 4.6 was released 26 January 2026; the post describes it as starting "a period of polish, quality-of-life improvements, and doubled-down effort on performance optimization" — [Godot 4.6 release post](https://godotengine.org/article/godot-4-6-all-about-your-flow/)
- [Official] Godot 4.7 was released 18 June 2026 (over 300 contributors, over 1,600 pull requests; headline items: HDR output, Control offset transforms, new Asset Store, standalone Android export) — [Godot 4.7 release post](https://godotengine.org/article/godot-4-7-lights-camera-action/)
- [Official] 4.7.1 followed on 14 July 2026 (78 fixes), 4.7.2 on 18 August 2026 (57 fixes from 39 contributors) — [4.7.1](https://godotengine.org/article/maintenance-release-godot-4-7-1/), [4.7.2](https://godotengine.org/article/maintenance-release-godot-4-7-2/)
- [Official, own check] No 4.7.3 post exists in the Godot website repository on 6 December 2026 (the file for it returns "not found", while 4.7.1, 4.7.2 and 4.8 RC 2 exist); a third-party tracker verified 4.7.2 as the stable baseline on 30 November 2026 — [Godot website repository, blog posts](https://github.com/godotengine/godot-website/tree/master/collections/_article), [version table of awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/main/docs/VERSION-SUPPORT.md)
- [Official] Godot 4.8: beta 1 on 15 October 2026 (feature freeze), RC 1 on 27 November 2026, RC 2 on 4 December 2026 ("the last chance to report critical regressions before the stable version drops"); the `master` branch reports version 4.8.0 status `rc` — [4.8 beta 1](https://godotengine.org/article/dev-snapshot-godot-4-8-beta-1/), [4.8 RC 2](https://godotengine.org/article/release-candidate-godot-4-8-rc-2/), [version.py](https://github.com/godotengine/godot/blob/master/version.py)

**Release cadence and support**
- [Official] "New minor versions are released 2-3 times a year"; there are no LTS releases; a release is supported at least until the next stable version has received its first patch update. Support table: 4.8 "Q4 2026 (estimate)", in development; 4.7 and 4.6 fully supported; 4.5 security/platform fixes only; 4.4 end of life — [Godot release policy](https://docs.godotengine.org/en/latest/about/release_policy.html)
- [Official] The policy recommends installing patch releases "as soon as possible" and minor releases "as soon as you are able", with time set aside to read the migration guide and test for regressions — [Godot release policy](https://docs.godotengine.org/en/latest/about/release_policy.html)

**What 4.5 added (September 2025)**
- [Official] Rendering: stencil support in shaders (outlines, x-ray, cel-shading effects) on all renderers; SMAA; ambient specular occlusion; bent normal maps; export-time **shader baker**; cull-mask overhaul for lights and decals — [4.5 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-5-beta-1/)
- [Official] Animation/physics: `BoneConstraint3D`; the 3D fixed-timestep interpolation was rebuilt; nearly 20 fixes to the Jolt integration — [4.5 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-5-beta-1/)
- [Official] Import/Windows: materials can again be extracted for many assets at once from the Import dock; scripts can be attached in the Advanced Import Settings; exe icon and product metadata are set without the external `rcedit` tool; the official Windows binaries are signed with a new code-signing certificate; Windows 7/8.1 support dropped — [4.5 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-5-beta-1/)

**What 4.6 added (January 2026)**
- [Official] Animation: a new inverse-kinematics framework on `SkeletonModifier3D` with eight classes, among them `TwoBoneIK3D`, `FABRIK3D`, `CCDIK3D`, `JacobianIK3D`, `SplineIK3D`; plus `BoneTwistDisperser3D` and `LimitAngularVelocityModifier3D` — [4.6 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-6-beta-1/)
- [Official] Physics: Jolt lost its experimental label and is the default 3D physics engine for newly created projects (not applied retroactively) — [4.6 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-6-beta-1/)
- [Official] Windows: Direct3D 12 was brought to parity with Vulkan and became the default RenderingDevice driver on Windows, to sidestep outdated Vulkan drivers — [4.6 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-6-beta-1/)
- [Official] Rendering: glow now blends before tonemapping and the default glow blend mode changed to `screen` with new default levels (listed as a breaking visual change); AgX tonemapper gained `white` and `contrast`; screen-space reflections were rewritten for higher quality at lower cost; reflection probes use octahedral maps; TAA ghosting reduced; LOD generation improved — [4.6 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-6-beta-1/)
- [Official] GDScript: Tracy profiler support, opt-in warning for calling a coroutine without `await`, "step out" in the debugger; the 2D renderer batching became 1.1× to 7× faster in GPU-bound cases — [4.6 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-6-beta-1/)

**What 4.7 added (June 2026)**
- [Official] Rendering: HDR output (Windows, Apple, Linux/Wayland); `AreaLight3D` for real-time rectangular lights; nearest-neighbour scaling for 3D viewports (crisp low-resolution 3D); `DrawableTexture`; Vulkan ray-tracing groundwork (infrastructure, not a finished feature); clearcoat fixes; 3D scale and rotation in particle processing; inline previews in the text shader editor — [4.7 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-7-beta-1/)
- [Official] Animation: optimizations of Animation resource/library/mixer/player and of `AnimationTree`; `AwaitTweener`; collapsible groups in the animation track editor — [4.7 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-7-beta-1/)
- [Official] Breaking changes to note: Jolt `SoftBody3D` defaults changed, `Area3D` now reports soft-body overlaps under Jolt, particle angular velocity fixed — [4.7 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-7-beta-1/)
- [Official] The new Godot Asset Store (announced 22 May 2026) replaces the Asset Library and is integrated in 4.7; it adds reviews, ratings, multiple versions per asset. Buying and selling assets is still a roadmap item, not available yet — [Introducing the Godot Asset Store](https://godotengine.org/article/introducing-the-godot-asset-store/)

**What 4.8 will add (RC 2, 4 December 2026)**
- [Official] 3D/VFX: native `Trail3D` node; decals can be animated; decals now also work in the Compatibility renderer — [4.8 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-8-beta-1/)
- [Official] Rendering: multi-bounce ambient-occlusion approximation (AO no longer over-darkens); screen-space contact shadows for directional lights; mip-level texture streaming (large VRAM reduction); directional lightmap specular; alpha-coverage-preserving mipmaps; fixed directional shadow culling for orthogonal cameras; node groups in visual shaders — [4.8 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-8-beta-1/)
- [Official] Physics/scripting: typed, non-allocating query results (`intersect_ray_into`, `cast_motion_into`, e.g. `PhysicsIntersectRayResult3D`); Jolt 5.6.0; object property access 1.6× faster; cleaner text serialization of objects for smaller version-control diffs; GDScript warnings underline only the affected expression — [4.8 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-8-beta-1/)
- [Official] 4.8 items that can break existing GDScript: "Disallow strings as comments", "Forbid scripts from inheriting their own inner classes", `LookAtModifier3D.is_interpolating()` value fixed (was inverted) — [4.8 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-8-beta-1/)
- [Official] RC 2 reverted three late changes (PackedScene metadata support, a Variant destructor optimization, an import reload fix) — a sign that the last weeks are regression fixing only — [4.8 RC 2](https://godotengine.org/article/release-candidate-godot-4-8-rc-2/)
- [Official] The documentation's migration page states "For most games and apps made with 4.7 it should be relatively safe to migrate to 4.8" — [Upgrading from 4.7 to 4.8](https://docs.godotengine.org/en/latest/tutorials/migrating/upgrading_to_godot_4.8.html)

**Shader compilation stutter**
- [Official] Since 4.4 Godot uses ubershaders and pipeline precompilation to avoid first-use hitches; this applies to Forward+ and Mobile only, not Compatibility. The docs call it "not a perfect solution" and provide monitors to find remaining cases (e.g. effects first instanced during gameplay) — [Reducing stutter from shader compilations](https://docs.godotengine.org/en/latest/tutorials/performance/pipeline_compilations.html)
- [Official] The shader baker (since 4.5) is off by default and is enabled per export preset; it shortens the first start, "especially ... when using Direct3D 12", adds "a few megabytes" to the PCK, and "will generally not resolve existing stutters" — [Reducing stutter from shader compilations](https://docs.godotengine.org/en/latest/tutorials/performance/pipeline_compilations.html)

**Known weaknesses of Godot for 3D (2026)**
- [Official] Advanced effects have a stated cost: "SSAO has a significant performance cost", SSR "even more so than SSAO"; real-time GI is "usually more expensive" than baked techniques — [Introduction to global illumination](https://docs.godotengine.org/en/latest/tutorials/3d/global_illumination/introduction_to_global_illumination.html)
- [Official] Some Jolt joint properties (soft limits) are not supported; not relevant for character combat — [Using Jolt Physics](https://docs.godotengine.org/en/latest/tutorials/physics/using_jolt_physics.html)
- [Community, search summary] 2026 comparison articles list as Godot's 3D limits: no equivalents to Nanite, Lumen or MetaHuman; real-time GI, large-world coordinates and terrain tooling behind Unity HDRP and Unreal; more optimization work for high-fidelity 3D; sparse or outdated documentation for advanced 3D rendering and optimization; console ports only through third parties. The same sources agree Godot 3D works well for stylized or small-scale projects — [StraySpark: Godot 4.x in 2026](https://www.strayspark.studio/blog/godot-4-2026-vs-unreal-indie-developers-comparison), [Ocean View Games: Why We Picked Unity](https://oceanviewgames.co.uk/blog/posts/unity-vs-godot-vs-unreal-2026), [tryorbye: Godot problems 2026](https://www.tryorbye.com/products/godot)
- [Official] Adoption context: the Godot Foundation reports that the number of Godot games released on Steam shows "strong signs of exponential growth" (data to February 2026) — [Godot usage and engine growth](https://godotengine.org/article/godot-growth-stats-2026/)

### Inferences
- The project's statement "4.7.2 is the newest stable version in December 2026" is correct today but will be outdated within weeks. A sensible plan: stay on 4.7.2 now, move to 4.8 after 4.8.1 appears (the policy supports 4.7 until then).
- Nothing in 4.8 is required for Hellbound, but three additions fit a melee game directly: `Trail3D` (weapon swings), screen-space contact shadows (grounding characters seen from above), animated decals (telegraph markers, blood, scorch marks).
- AI-written GDScript that uses bare string literals as comments or docstrings may need cleanup for 4.8 ("Disallow strings as comments"); whether this is an error or a warning was not verified.
- Tutorials and AI answers older than January 2026 describe the old glow blending; glow settings copied from them will look different in 4.6+.
- The weaknesses named by the community (photorealism, open worlds, consoles) do not touch this game's profile (stylized, room-based, PC only).

### Gaps
- The `/releases/4.5/`, `/releases/4.6/`, `/releases/4.7/` overview pages could not be opened; the feature lists above come from the beta-1 round-up posts, which may omit items added between beta and stable.
- No first-hand 2026 post-mortem of a shipped 3D Godot game was found (a search on "Road to Vostok" was cut off by the search budget). The weakness list rests on comparison blogs, not on shipped-project reports.
- No official roadmap for 4.9 was found; "what is planned next" beyond 4.8 is unknown.
- The 4.7 beta listed a known issue "system hard freeze when opening a project with Vulkan as renderer" (GH-116414); whether it was fixed before 4.7 stable was not verified.

## 2. Godot versus Unity 6.x, Unreal Engine 5.x and others for a solo developer working through AI coding agents

### Takeaway
There is no strong reason to leave Godot. For this profile Godot has the simplest licence (MIT, no thresholds), human-readable scene files and a first-class headless command line that the project already uses; Unity 6.3 LTS is the only serious alternative (larger asset market, official agent tooling in beta, free below $200k) and Unreal is the worst fit for agent-driven work (binary assets, slowest edit-compile-test loop).

### Cited Findings
**Godot**
- [Official] Godot is MIT-licensed; no royalties or revenue thresholds — [Godot FAQ](https://docs.godotengine.org/en/latest/about/faq.html)
- [Official] Scene files (`.tscn`) are "mostly human-readable and easy for version control systems to manage" — [TSCN file format](https://docs.godotengine.org/en/latest/engine_details/file_formats/tscn.html)
- [Official] The command line offers `--headless`, `--script`, `--check-only` (parse only), `--import`, `--quit-after`, `--fixed-fps`, `--write-movie`, and `--export-release <preset> <path>` for unattended builds — [Command line tutorial](https://docs.godotengine.org/en/latest/tutorials/editor/command_line_tutorial.html)
- [Community tool] Test frameworks: GUT 9.7.1 targets Godot 4.7.x and has a command-line interface; gdUnit4 tests GDScript, C# and scenes — [GUT](https://github.com/bitwes/Gut), [gdUnit4](https://github.com/MikeSchulze/gdUnit4)
- [Community tool] The open-source Godot MCP server lets agents launch the editor, run a project, capture debug output and create or edit scenes — [Coding-Solo/godot-mcp](https://github.com/Coding-Solo/godot-mcp)

**Unity**
- [Official, search summary] Unity Personal is free up to $200,000 revenue and funding in the prior 12 months; Unity Pro is required above that and costs $2,310 per seat per year (or $210 per month); Enterprise is required above $25 million; Pro and Enterprise prices rose 5% on 12 January 2026 — [Unity pricing updates](https://unity.com/products/pricing-updates)
- [Secondary] Unity 6.3 LTS is the long-term-support line (patch 6000.3.29f1 released 19 November 2026; verified 30 November 2026) — [version table of awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/main/docs/VERSION-SUPPORT.md)
- [Secondary, search summary] Unity 6.3 LTS was released 4 December 2025 with two years of support — [BrewMonster: Unity 6 in 2026](https://brewmonster.vn/en/blog/unity-6-whats-new/)
- [Vendor claim / Community, search summary] Unity's AI tools went into open beta on 1 May 2026 and are still beta: in-editor assistant (included in Pro, Enterprise, Industry), plus a CLI, MCP server and plugin for coding agents (free; Claude Code and Codex are named) — [Unity blog: AI tools in beta](https://unity.com/blog/unity-ai-how-to-get-started), [AIGamer guide](https://www.aigamer.gg/guides/unity-ai-mcp-claude-code)
- [Community tool] The community "MCP for Unity" is MIT-licensed, supports Unity 2021.3 LTS to 6.x, exposes 48 tool entry points (scenes, scripts, assets, tests, builds) and is "not affiliated with Unity Technologies" — [CoplayDev/unity-mcp](https://github.com/CoplayDev/unity-mcp)

**Unreal Engine**
- [Official, search summary] The standard licence charges a 5% royalty on worldwide gross revenue above the first $1 million USD — [Unreal Engine website](https://www.unrealengine.com/release)
- [Secondary, search summary] Guides describe the $1 million threshold as lifetime and per product; statements on Epic Games Store exemptions and a 3.5% rate conflict between sources — [300Mind: Unreal licensing explained](https://300mind.studio/blog/unreal-engine-licensing-royalties/)
- [Secondary] Unreal Engine 5.8 is the stable line (released 17 June 2026 per Wikipedia; hotfix 5.8.4); 5.9 has been in preview since 9 November 2026 — [Wikipedia: Unreal Engine 5](https://en.wikipedia.org/wiki/Unreal_Engine_5), [version table of awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/main/docs/VERSION-SUPPORT.md)

**Experience reports on AI coding agents per engine (2026)**
- [Community, search summary] A developer who moved a game from Unity to Godot found AI assistance noticeably smoother; reason given: agents read and write text, Godot scenes are text, Unity uses YAML with GUIDs, Unreal uses binary `.uasset` — [DEV: Why AI writes better game code in Godot than in Unity](https://dev.to/mistyhx/why-ai-writes-better-game-code-in-godot-than-in-unity-10hf)
- [Community, search summary] Comparison guides: Unity has the most documented official agent path; Unreal's edit-compile-test loop is the slowest of the three and Blueprints sit outside plain text; no source shows a controlled comparison, and one guide states that neither engine gets an automatic win — [apisrouter: Godot vs Unity for AI-assisted games](https://apisrouter.com/godot-vs-unity-for-ai-games), [TechYorker 2026 guide](https://techyorker.com/unreal-engine-vs-unity-vs-godot-for-ai-assisted-game-development-2026-guide/)
- [Community, search summary; exact pages not confirmed] Claude Code with Godot 4: the agent runs the game headless, reads the error with file and line, fixes and reruns; a case study reports more than 400 headless tests for a 2D RPG that catch regressions the agent causes in other files. Stated limits: a successful command does not prove the game looks or plays right, and agents mix Godot 3 code into Godot 4 projects unless the version is pinned in `CLAUDE.md` — [DEV: Claude Code for Godot in 2026](https://dev.to/orellanaed/claude-code-for-godot-in-2026-connect-it-to-your-game-and-what-it-builds-37md), [GameDevAIHub: What works and what breaks](https://gamedevaihub.com/claude-code-game-development/)
- [Community] A cross-engine agent-skills project (79 skills, 12 engines) verified its Godot examples by running Godot 4.7.2 headless, but lists as "Not run: the Unity Editor, Unreal Editor, Roblox Studio and .NET builds of Godot C#" — [evals/RESULTS.md](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/main/evals/RESULTS.md)

**Other candidates**
- [Official] Stride: MIT-licensed C# engine; building requires the .NET 10 SDK — [Stride README](https://github.com/stride3d/stride)
- [Official] Flax: source access is "strictly governed by the Flax Engine End User License Agreement" (not open source) — [Flax README](https://github.com/FlaxEngine/FlaxEngine)
- [Official] Bevy: "still in the early stages of development. Important features are missing. Documentation is sparse"; a release with breaking API changes arrives about every 3 months — [Bevy README](https://github.com/bevyengine/bevy)
- [Conflicting] Bevy's current version: a third-party tracker lists 0.20.1 as released (checked 30 November 2026), while Bevy's own main branch still carries the version string `0.20.0-dev`; not resolved — [version table](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/main/docs/VERSION-SUPPORT.md); contradicted by [Bevy Cargo.toml](https://github.com/bevyengine/bevy/blob/main/Cargo.toml)

### Inferences
- Switching would discard a working headless simulation and combat prototype and the project rule "the rules exist only once" (same GDScript classes in simulation and game), which rests on Godot's `--headless --script` mode. Unity and Unreal can run batch-mode tests too, but need a full editor installation, a licence login and longer start-up; the skills project not running them is indirect evidence of that friction.
- Licence cost is a non-issue for all three at hobby scale and for a small commercial release (Godot: nothing; Unity: free below $200k; Unreal: free below $1M per title). Godot alone has no terms that the vendor can change later.
- Unity's real advantages for this project would be the asset market and mature humanoid retargeting; Godot's weakness here is the smaller market (paid assets are not yet sold in the official store), which matters less when assets are AI-generated.
- Bevy (no stable API, no editor workflow comparable to Godot), Flax (proprietary EULA) and Stride (small community) offer no advantage that offsets the loss of existing work. A web stack is ruled out by the PC-only, 3D-with-fog target.

### Gaps
- Official Unity and Epic pages were not opened; Unity's 2026 minor-version timeline (6.4–6.7) is contradictory in the search summaries and left out.
- Flax royalty terms, Stride's current release number and date, and Bevy's 2026 feature state were not verified (search cut off).
- No 2026 source compared animation-retargeting tooling across engines (Unity Humanoid, Unreal IK Retargeter, Godot BoneMap).
- All AI-agent experience reports are anecdotal; several come from tool vendors (ziva.sh, summerengine.com, gdevelop.io) and were excluded or should be discounted.

## 3. 3D versus 2D/2.5D for the action part with AI-generated assets

### Takeaway
The evidence found is thin and mostly vendor-written; no 2026 practitioner comparison of both paths was found. What exists says AI-rigged 3D humanoids reach prototype quality quickly but bring non-standard bone names and stiff stock animations, while AI sprite-sheet tools still struggle most with frame-to-frame consistency. For humanoid demons that share one skeleton, real-time 3D remains the cheaper path per additional enemy.

### Cited Findings
**AI-generated rigged 3D characters**
- [Community, search summary] A 2026 hands-on test in Unreal Engine 5 and Blender found Meshy's humanoid auto-rig fast and its standard humanoid output clean, but its skeleton uses non-standard spine and clavicle bone names that the Unreal retargeter did not detect automatically (extra retarget work); the stock animations were of acceptable quality but did not match modern game movement — [StraySpark: AI auto-rigging showdown 2026](https://www.strayspark.studio/blog/ai-auto-rigging-showdown-2026-tripo-meshy-cascadeur-mixamo)
- [Community, search summary; exact page not confirmed] A separate hands-on Meshy review: the rig placed shoulders, elbows, knees and hips correctly on the first try; the preset walk cycle was "functional, if slightly stiff"; the reviewer expects prototype or background-character quality, not motion-capture quality — [AI Gaming Dev: Meshy review 2026](https://aigamingdev.com/blog/meshy-review/), [FrameSixty: Meshy review](https://framesixty.com/meshy-ai-3d-review/)
- [Community, search summary; exact page not confirmed] Sources disagree on Tripo: one says its rigging is basic and only on paid tiers (from $12 per month), another says rigging is integrated and topology is cleaner (quad-based). Many "Meshy wins" comparisons are published by Meshy itself — [OnyxRanked: Tripo vs Meshy 2026](https://onyxranked.com/tripo-ai-vs-meshy-ai-2026/), [Meshy blog (vendor)](https://www.meshy.ai/blog/best-ai-tools-for-3d-game-assets)

**AI-generated 2D sprites and sprite sheets**
- [Vendor claim, search summary] Sprite tools state that they keep a character consistent across all animation frames — [AutoSprite](https://www.autosprite.io/), [Sprite Flow](https://spriteflow.io/)
- [Community, search summary] A comparison of seven tools (author's own subjective testing) ranked Scenario first for frame-to-frame consistency and found that at least one fast pipeline trades away the frame-level consistency that animation needs — [AI Trend Blend comparison](https://aitrendblend.com/ai-sprite-sheet-animation-generator-comparison/)
- [Vendor claim, search summary] For top-down games, one tool produces a fixed four-direction, four-frame walk layout; its second pipeline generates a character, animates it with AI video and converts the clip to a sprite sheet, described as more flexible but less controlled. The same vendor suggests rendering 3D motion-capture clips into sprites (a pre-rendered route) — [Sorceress: AI sprite generator](https://sorceress.games/blog/ai-sprite-generator-pixel-walk-cycles-idles-and-vfx)

**What Godot provides for the 3D route**
- [Official] Animations are shared between skeletons by retargeting at import: a `BoneMap` with the `SkeletonProfileHumanoid` preset maps bones automatically where names allow, and manually otherwise; wrong or missing mappings are flagged but do not block the import — [Retargeting 3D skeletons](https://docs.godotengine.org/en/latest/tutorials/assets_pipeline/retargeting_3d_skeletons.html)
- [Official] The humanoid profile has 56 bones in four groups (Body, Face, LeftHand, RightHand); its reference pose is a T-pose facing +Z — [SkeletonProfileHumanoid](https://docs.godotengine.org/en/latest/classes/class_skeletonprofilehumanoid.html), [Retargeting 3D skeletons](https://docs.godotengine.org/en/latest/tutorials/assets_pipeline/retargeting_3d_skeletons.html)
- [Official] "Fix Silhouette" is not needed for T-pose models but should be enabled for A-pose models; it "cannot fix silhouettes which are too different", may not fix bone roll, and foot results can be bad depending on heel height. "Overwrite Axis" unifies rest poses but "can produce horrible results" if the original rest pose matters — [Retargeting 3D skeletons](https://docs.godotengine.org/en/latest/tutorials/assets_pipeline/retargeting_3d_skeletons.html)
- [Official] glTF 2.0 is the recommended import format; FBX is imported natively through the ufbx library; `.blend` files import through an installed Blender — [Available 3D formats](https://docs.godotengine.org/en/latest/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html)
- [Official] Godot 4.7 added nearest-neighbour scaling for 3D viewports, so 3D can be rendered at low resolution and shown crisp ("3D titles with pixel-art aesthetics") — [4.7 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-7-beta-1/)

### Inferences
- Effort scales differently. In 3D, one animation set (idle, move, three attacks, hit, death) serves every humanoid demon after retargeting; an elite is a scaled recolour; a new depth of hell is light, fog and colour. In 2D, each character needs every animation in every facing (typically 8 for free top-down movement), i.e. several hundred mutually consistent frames per character, and lighting or fog changes per depth must be faked or repainted. This is the area where AI sprite tools are reported weakest.
- Telegraphed melee attacks need exact, readable wind-up timing and hit windows; in 3D these attach to bones and animation tracks and can be adjusted by the coding agent as numbers. Sprite timing is baked into frames.
- A pre-rendered 3D-to-sprite route still needs the rigged, animated 3D model first, so it adds a step without removing the hard part. If a hand-drawn or pixel look is wanted later, low-resolution 3D with nearest-neighbour scaling (4.7) gives a 2.5D look from the same assets.
- The top-down distance, dark palette, fog and glow hide typical flaws of AI meshes and textures and help assets from different tools look coherent; this supports the 3D decision.
- The main technical risk of the planned pipeline is the skeleton that Meshy or Tripo delivers (bone names, rest pose, bone roll). The existing plan (verify T-pose and mappable bone names with the first character; rename in Blender or use "Fix Silhouette" otherwise) matches what the Godot documentation and the one independent test indicate. Stock AI animations are likely too stiff for the hero; a separate source of attack animations may be needed.

### Gaps
- No 2026 practitioner report with hours per character for either path was found; the planned search for solo-developer workflow reports was cut off by the search budget.
- No independent test of Meshy or Tripo rigs imported into Godot's humanoid retargeting was found (the one independent test used Unreal and Blender).
- Prices, licence terms and output formats of Higgsfield, Meshy and Tripo were not researched here.
- Whether AI sprite tools can produce attack animations with consistent weapon arcs in 8 directions is unverified; only walk cycles are documented in the sources found.

## 4. Settings inside Godot: language, renderer, and the features for a dark, foggy, glowing look

### Takeaway
Typed GDScript in the standard (non-.NET) build and the Forward+ renderer are the right settings: scripting speed is not the bottleneck at this scale, GDScript keeps the headless agent loop simple, and Forward+ is the only renderer with volumetric fog. The look can be carried by volumetric fog, glow, depth fog, tonemapping and a handful of shadowed lights; the expensive options (SDFGI, SSR, SSAO) are optional and should be switchable.

### Cited Findings
**Language**
- [Official] "In most games, the scripting language itself is not the cause of performance problems"; GDScript and C# are "within the same order of magnitude"; C# is faster for pure computation but "can be slower than GDScript when making many Godot API calls, due to the cost of marshalling", and garbage collection can cause stutter; C++ through GDExtension is fastest but slower to develop — [Godot FAQ](https://docs.godotengine.org/en/latest/about/faq.html)
- [Official] GDScript is "the recommended language"; "C# support is still relatively new, and as such, you may encounter some issues" — [Godot FAQ](https://docs.godotengine.org/en/latest/about/faq.html)
- [Official] Typed GDScript "improves performance by using optimized opcodes when operand/argument types are known at compile time" — [Static typing in GDScript](https://docs.godotengine.org/en/latest/tutorials/scripting/gdscript/static_typing.html)
- [Official] C# needs the separate .NET build of the editor plus the .NET SDK; Godot 4.8 requires .NET 10 or later — [C# basics](https://docs.godotengine.org/en/latest/tutorials/scripting/c_sharp/c_sharp_basics.html)
- [Secondary] Godot 4.7 projects target .NET 8, which has been out of support since 10 November 2026 — [version table of awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/main/docs/VERSION-SUPPORT.md)
- [Official] 4.8 gives GDScript typed, allocation-free physics queries, removing a common per-frame cost of ray and shape casts — [4.8 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-8-beta-1/)
- [Community, search summary] The main reported AI failure with GDScript is version drift (Godot 3 syntax in Godot 4 projects), mitigated by pinning the version in the agent's instructions and by running the engine headless after each change — [GameDevAIHub: What works and what breaks](https://gamedevaihub.com/claude-code-game-development/)

**Renderer**
- [Official] Forward+ is "the most advanced renderer, suited for desktop platforms only" and the default on desktop; the docs advise it for desktop 3D games that want advanced features — [Overview of renderers](https://docs.godotengine.org/en/latest/tutorials/rendering/renderers.html)
- [Official] Only Forward+ supports volumetric fog, SDFGI, VoxelGI, SSIL, screen-space reflections, TAA, FSR2 and subsurface scattering. Mobile lacks all of these and SSAO, and is limited to 8 omni and 8 spot lights per mesh; Forward+ is clustered with up to 512 lights per cluster and no per-surface decal limit. In 4.7 the Compatibility renderer has no decals and no depth of field — [Overview of renderers](https://docs.godotengine.org/en/latest/tutorials/rendering/renderers.html)
- [Official] Glow, depth and height fog, tonemapping and colour adjustments work in all three renderers — [Overview of renderers](https://docs.godotengine.org/en/latest/tutorials/rendering/renderers.html)
- [Official] If neither Vulkan nor Direct3D 12 works on a player's PC, the game falls back to the Compatibility renderer and "may look different than the intended appearance"; the fallback can be disabled in the project settings — [Overview of renderers](https://docs.godotengine.org/en/latest/tutorials/rendering/renderers.html)
- [Official] Hardware for an exported Forward+ game: minimum integrated graphics with Vulkan 1.0 or Direct3D 12 (feature level 12_0), e.g. Intel HD Graphics 510; recommended a dedicated GPU with Vulkan 1.2, e.g. GeForce GTX 1050 or Radeon RX 460, and 4 GB RAM; Windows 10 or later — [System requirements](https://docs.godotengine.org/en/latest/about/system_requirements.html)

**Features that carry the look, and their cost**
- [Official] Volumetric fog: Forward+ only; can be combined with ordinary fog; `FogVolume` nodes add or subtract local fog. Cost is tuned with the project settings Volume Size, Volume Depth and Use Filter; temporal reprojection has a "minimal" cost but makes fast-moving lights and fog volumes leave trails; dense fog can show banding — [Volumetric fog and fog volumes](https://docs.godotengine.org/en/latest/tutorials/3d/volumetric_fog.html)
- [Official] Global illumination, fastest to slowest: ReflectionProbe, LightmapGI (both "suited for integrated graphics"), VoxelGI, SSIL, SDFGI. For desktop games the docs suggest starting with SDFGI because it needs the least setup, and offering a setting to disable it on weak GPUs; LightmapGI is baked and cannot change at runtime — [Introduction to global illumination](https://docs.godotengine.org/en/latest/tutorials/3d/global_illumination/introduction_to_global_illumination.html)
- [Official] SSAO "has a significant performance cost"; SSR costs more than SSAO — [Introduction to global illumination](https://docs.godotengine.org/en/latest/tutorials/3d/global_illumination/introduction_to_global_illumination.html)
- [Official] Glow was reworked in 4.6 (blend before tonemapping, default mode `screen`); desktop glow uses a bicubic filter that looks better but has a performance cost — [4.6 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-6-beta-1/), [Environment and post-processing](https://docs.godotengine.org/en/latest/tutorials/3d/environment_and_post_processing.html)
- [Official] Stencil effects (outlines, x-ray silhouettes behind walls) since 4.5; `AreaLight3D` since 4.7; `Trail3D`, animated decals, contact shadows and multi-bounce AO in 4.8 — [4.5 beta 1](https://godotengine.org/article/dev-snapshot-godot-4-5-beta-1/), [4.7 beta 1](https://godotengine.org/article/dev-snapshot-godot-4-7-beta-1/), [4.8 beta 1](https://godotengine.org/article/dev-snapshot-godot-4-8-beta-1/)
- [Official] Jolt is the default 3D physics engine for new projects since 4.6 — [Using Jolt Physics](https://docs.godotengine.org/en/latest/tutorials/physics/using_jolt_physics.html)

### Inferences
- Keep typed GDScript. A game with one hero and a few dozen enemies is far below the load where script speed matters; the world simulation already runs in pure GDScript; C# would add a second toolchain (.NET SDK, .NET editor build, a .NET version jump between 4.7 and 4.8) with no measurable benefit. GDExtension is a reserve for a proven hotspot only.
- Keep Forward+. Volumetric fog is central to the intended look and exists nowhere else; Mobile's 8-lights-per-mesh limit would also constrain glowing effects.
- A low-risk look recipe: dark ambient light, one or two shadow-casting lights per room plus cheap unshadowed omni lights for glow sources, volumetric fog with `FogVolume` nodes per room, depth fog for distance, glow, AgX or filmic tonemapping, colour adjustment per depth of hell, decals for telegraphs. Treat SDFGI, SSAO and SSR as optional quality settings. Emissive materials plus glow give the "glowing" read without any GI.
- Because rooms are chained from a kit, baked LightmapGI would add a bake step per room for little gain in a dark, fog-heavy scene; real-time lights without GI are the simplest robust choice.
- Enable the shader baker in the Windows export preset (Direct3D 12 is the default driver and benefits most) and check the pipeline-compilation monitors once with effects that first appear mid-fight (hit sparks, trails, decals).
- Players with old GPUs silently get the Compatibility fallback without volumetric fog; for friends' PCs it is safer to disable the fallback and show an error than to ship a different-looking game ("lay errors open").

### Gaps
- No measured frame-time cost of volumetric fog, SDFGI or glow on mid-range GPUs (e.g. GTX 1060, RTX 3060) was found; the planned search was cut off. The docs give only qualitative statements, so costs must be measured on the developer's PC.
- No 2026 benchmark of GDScript versus C# in Godot 4.7 was found, and no study of LLM code quality per language; the recommendation rests on official statements and anecdotal agent reports.
- Whether Godot 4.7's AnimationTree optimizations are enough for many simultaneously animated skinned characters was not quantified (irrelevant at 10–30 enemies, relevant for large wave fights).

## 5. Distribution: Windows build for friends, and what a later Steam release needs

### Takeaway
A Windows build is one headless export command and a folder with an exe and a `.pck`; unsigned builds trigger the SmartScreen "Windows protected your PC" prompt, and as an individual in the EU the cheap Azure signing service is not available, so for friends the practical route is unsigned plus "Run anyway". A Steam release needs the GodotSteam extension (current for Godot 4.7) and Steamworks setup, not an engine change.

### Cited Findings
**Exporting**
- [Official] Export produces an optimized executable without editor and debugger plus a `data.pck`; the PCK can be embedded into the exe up to about 3.89 GB total; x86_64 is the default architecture — [Exporting for Windows](https://docs.godotengine.org/en/latest/tutorials/export/exporting_for_windows.html)
- [Official] Unattended export: `godot --headless --path <project> --export-release <preset> game.exe`; the preset must exist in `export_presets.cfg` — [Command line tutorial](https://docs.godotengine.org/en/latest/tutorials/editor/command_line_tutorial.html)
- [Official] Since 4.5 the exe icon and product metadata are written by Godot itself (no `rcedit`) — [4.5 beta 1 highlights](https://godotengine.org/article/dev-snapshot-godot-4-5-beta-1/)
- [Official] Godot can sign automatically on export using `SignTool.exe` from the Windows SDK (or `osslsigncode` on other systems); a code-signing certificate is required — [Exporting for Windows](https://docs.godotengine.org/en/latest/tutorials/export/exporting_for_windows.html)
- [Official] Size: the official export templates are already stripped of debug symbols; they can only be made smaller by compiling custom templates (size optimization, link-time optimization, an engine build profile that drops unused features). Packing the build with 7-Zip's strongest ZIP setting saves 1–5 MB on average compared with a normal ZIP; "Platforms like Steam already apply their own compression" — [Optimizing a build for size](https://docs.godotengine.org/en/latest/engine_details/development/compiling/optimizing_for_size.html)

**Code signing and SmartScreen (Microsoft documentation dated April/May 2026)**
- [Official] Unsigned file: SmartScreen shows "Windows protected your PC" and the user must choose "Run anyway"; unsigned files build reputation anew with every update. A self-signed certificate behaves like no signature — [Microsoft: SmartScreen reputation for developers](https://github.com/MicrosoftDocs/windows-dev-docs/blob/docs/hub/apps/package-and-deploy/smartscreen-reputation.md)
- [Official] Signing does not remove the warning at once: reputation builds over time; "it can take several weeks and hundreds of clean installs". EV certificates no longer bypass SmartScreen (removed in 2024) — [Microsoft: SmartScreen reputation for developers](https://github.com/MicrosoftDocs/windows-dev-docs/blob/docs/hub/apps/package-and-deploy/smartscreen-reputation.md)
- [Official] On Windows 11, Smart App Control can block unsigned files outright unless they have a positive reputation — [Microsoft: SmartScreen reputation for developers](https://github.com/MicrosoftDocs/windows-dev-docs/blob/docs/hub/apps/package-and-deploy/smartscreen-reputation.md)
- [Official] Options and prices: Azure Artifact Signing (formerly Trusted Signing) about $9.99 per month, available to organizations in the USA, Canada, EU and UK but to **individuals only in the USA and Canada**; OV certificate from a certificate authority $150–300 per year, worldwide, private key on a hardware token; EV $400+ per year, no longer recommended — [Microsoft: Code signing options](https://github.com/MicrosoftDocs/windows-dev-docs/blob/docs/hub/apps/package-and-deploy/code-signing-options.md)
- [Secondary, search summary] A third-party price guide puts an OV certificate for an individual outside the USA and Canada at about $310–510 at SSL.com including token or cloud signer — [shattered.io price comparison](https://shattered.io/code-signing-certificate-azure-artifact-signing-vs-ssl-com-digicert-sectigo-2026/)

**Steam**
- [Community tool, search summary; exact pages not confirmed] GodotSteam v4.24 (November 2026) targets Steamworks SDK 1.65; the GDExtension variant requires Godot 4.4 or newer and works with the stock 4.7 editor; a module build for Godot 4.7.2 also exists — [GodotSteam in the Godot Asset Store](https://store.godotengine.org/asset/godotsteam/godotsteam-gdextension/), [GodotSteam GDExtension changelog](https://godotsteam.com/changelog/gdextension/), [Indie Tooling: first Steam build in Godot 4.7](https://indietooling.com/posts/godot-4-7-steam-build-checklist)
- [Official] The Godot Foundation names GodotSteam among the popular community plugins it wants to support through the new Asset Store — [Introducing the Godot Asset Store](https://godotengine.org/article/introducing-the-godot-asset-store/)
- [Community tool, search summary] An alternative Steam integration, "Foundation for Steamworks", is built against SDK 1.64 — [Foundation for Steamworks](https://store.godotengine.org/asset/heathen-engineering/foundation-for-steamworks/)
- [Community, search summary] A 2026 checklist article covers the first Steam build from Godot 4.7 — [Indie Tooling: first Steam build in Godot 4.7](https://indietooling.com/posts/godot-4-7-steam-build-checklist)

### Inferences
- For friends: export unsigned, zip the folder, and tell them to click "More info" then "Run anyway". Paying for a certificate brings little, because even a signed new exe shows the prompt until reputation has built up, which a handful of downloads will never achieve. Friends with Smart App Control enabled on Windows 11 may not be able to run the build at all; that needs a test on one such PC.
- For a commercial release, Steam removes most of the signing problem in practice because the Steam client installs the files; this is common practice but was not verified against a source here.
- Use the GDExtension variant of GodotSteam so the standard Godot editor and the existing headless workflow stay unchanged; isolate Steam calls behind one script so the simulation and tests run without Steam.
- The AGENTS.md rule that assets stay out of Git has a consequence for distribution: a build can only be produced on the machine that has the asset folder, so the export command belongs in a local script, not in a cloud CI.

### Gaps
- The actual size of the Godot 4.7.2 Windows release template and of a minimal exported game was not found in the documentation; the download page could not be opened.
- Steam requirements were not researched from Valve's own pages (search budget exhausted): the Steam Direct fee, store-page and build review lead times, and depot upload steps need checking at partner.steamgames.com.
- Whether Valve's 2026 rules on disclosing AI-generated content affect a game with AI-made assets was not researched here.
- GodotSteam's own site and repository could not be opened; version numbers come from search summaries, which disagreed slightly on dates (8 versus 10 November 2026).
