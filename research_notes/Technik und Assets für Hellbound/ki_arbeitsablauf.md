# AI-assisted development workflow and automation tooling for Godot 4.7 (state: 6 December 2026)

> **Research constraints (read first).** (1) The session's shared web-search budget ran out after about 25 searches, so several sub-topics rest on few sources or are listed as gaps. (2) Page fetches only reached `github.com`; `gdaimcp.com`, `forum.godotengine.org`, `dev.to`, `www.blender.org`, `docs.meshy.ai` and `www.3daistudio.com` were blocked by the session's network settings. Facts from those hosts come from search-result excerpts only and are marked "(excerpt, page not opened)". (3) To settle conflicting sources I ran the official Godot 4.7.2 Linux binary (`4.7.2.stable.official.ed1daf0bf`) in this GPU-less Ubuntu 24.04 cloud container (Mesa 25.2.8, Xvfb 21.1.12). Those results are marked **[own measurement]** and link to the release the binary came from. They are measured on Linux only, not on Windows.
>
> Labels: **[official]** = engine/tool maker's own docs or repo, **[vendor]** = claim by someone selling or promoting the product, **[community]** = user report, blog, issue or pull request.

## 1. How well do AI coding agents handle GDScript and the Godot 4.x API in 2026? Failure modes and mitigations

### Takeaway
No benchmark comparing Claude Code, Codex, Cursor or Gemini CLI on GDScript was found; community and vendor reports agree on one main failure family (Godot 3 syntax and invented or outdated API names) plus a second, less obvious one: Godot's headless exit codes hide many failures, so an agent "verifies" broken code as green. The strongest mitigations found are cheap and already fit the project: typed GDScript with typing warnings set to **Error** (measured: turns an invented method name into a parse failure with exit code 1), a per-file `--check-only` pass, and a test wrapper that reads the log as well as the exit code.

### Cited Findings

**Failure modes reported**
- [vendor] A code-review vendor lists the typical AI mistakes in Godot 4 projects: Godot 3 code in a Godot 4 project, hallucinated APIs that do not exist, physics bodies moved in the wrong callback, and signal wiring with deprecated patterns (excerpt, page not opened) — [Surmado blog](https://www.surmado.com/blog/ai-mistakes-in-godot-4-code)
- [community] A published agent skill file states that LLMs "frequently generate the OLD syntax", naming `export var` and `onready var` instead of `@export` and `@onready` (excerpt) — [major-ai-skills godot SKILL.md](https://unpkg.com/major-ai-skills@2.3.0/skills/godot/SKILL.md)
- [vendor] A DEV article by the maker of a Godot AI tool gives the cause as training data that "still overrepresents Godot 3 tutorials"; its list of seven wrong API calls could not be read (excerpt, page not opened) — [DEV, "7 Godot 4 API calls your AI assistant still gets wrong"](https://dev.to/ziva/7-godot-4-api-calls-your-ai-assistant-still-gets-wrong-3ep6)
- [community] A Godot Forum user reports hitting these errors with AI tools and published rules to stop Claude Code and other tools from writing Godot 3 code (excerpt, page not opened) — [Godot Forum thread 145651](https://forum.godotengine.org/t/3-godot-4-errors-that-dont-show-up-until-you-run-the-game/145651)
- [community] A second forum thread documents, as "measured, reproducible", headless Godot 4 operations that exit with status 0 although they failed (page not opened; details below come from other sources and my own measurement) — [Godot Forum thread 145990](https://forum.godotengine.org/t/things-that-exit-0-in-godot-4-headless-even-though-they-failed-measured-reproducible/145990)
- [community] Scene files are a weak spot: signal connections, alignment and basic animations are configured in `.tscn` files rather than in scripts, which is hard for an AI to track (excerpt) — [DEV, winstonyallow on .tscn](https://dev.to/winstonyallow/godot-engine-tscn-lfb)
- [community] Context drift across sessions: one developer reports code "that contradicted systems built two sessions ago"; another notes that Claude Code draws context from adjacent code files, so code that does not match the intended design leads it to wrong conclusions (excerpts; attribution to the exact page not verified) — [DEV, "Building an RTS in Godot: what if Claude writes all code"](https://dev.to/datadeer/part-1-building-an-rts-in-godot-what-if-claude-writes-all-code-49f9); [itch.io devlog](https://russperry.itch.io/the-mormon-trail-rpg/devlog/1133249/dec-26-devlog)
- [community] Positive counterpoint: "Godot whole engine is text based", so Claude can read scenes and assets directly; the same commenter recommends documentation on axis systems and core classes plus a CLAUDE.md that points at the Godot source so the model can check its assumptions (excerpt) — [Hacker News, vblanco comments](https://news.ycombinator.com/threads?id=vblanco)

**UID and `.import` pitfalls**
- [official] Since Godot 4.4, scripts and shaders get `.uid` sidecar files; `.tscn`/`.tres` keep their UID in the file header — [Godot blog, "UID changes coming to Godot 4.4"](https://godotengine.org/article/uid-changes-coming-to-godot-4-4/)
- [official, issue tracker] Moving a file without its `.import` or `.uid` file gives it a new UID and breaks dependencies; copying files outside the editor is the usual cause, and duplicating inside the editor assigns a fresh UID automatically — [godot-docs issue 11216](https://github.com/godotengine/godot-docs/issues/11216)
- [community] A skill for agents says never to invent human-readable or reused `uid://` values by hand but to generate random ones through a CLI (excerpt) — [lobehub skill "generate-godot-uids"](https://lobehub.com/skills/fractaal-fractal-ai-generate-godot-uids)
- [community] A deleted or left-behind `.import` file is regenerated with default parameters, so import settings are lost (excerpt) — [rie blog, Godot import process](https://rie.codeberg.page/blog/asset_import/)

**Exit codes and class cache: what others measured**
- [community] Measured on Godot 4.3 (PR of 21 Sep 2026): `--headless --import` over a project with unparseable scripts exits 0; `--script` with a script that fails to parse exits 1; `ERROR:` lines printed while a script runs (`push_error`, failed resource load) leave the exit status at 0. Second trap: `class_name` is resolved through `.godot/global_script_class_cache.cfg`, which is not in version control, so every fresh checkout fails to parse scripts that use class names until an import has run — [ci-helpers PR 187](https://github.com/nikolareljin/ci-helpers/pull/187)
- [community] On Godot 4.7.2 (14 Oct 2026) a project's check script passed although a scene script had an undeclared identifier: `--import` and `--quit-after 2` both exited 0. Fix: grep the log for `SCRIPT ERROR` and `Failed to load script` in addition to the exit code — [BGLike PR 86](https://github.com/minjunkim-dev/BGLike/pull/86)
- [community] On Godot 4.8-dev6 a headless test calling `quit(1)` exited 0 inside one project while the same script exited 1 in an empty project; suspected cause a vendored GDExtension (not bisected). The project's wrapper now reads exit code and log together and fails any suite without a pass line — [Hoarbound issue 209](https://github.com/Nolavel/Hoarbound/issues/209)
- [community] A Godot MCP server's PR (29 Oct 2026) states that Godot 4.8 exits 0 when a `-s` script does not extend SceneTree/MainLoop, does not parse or cannot be opened — [zeegzoog/godot-mcp PR 72](https://github.com/zeegzoog/godot-mcp/pull/72); **not reproduced on 4.7.2**, where all three cases exit 1 (own measurement below)

**Exit codes on Godot 4.7.2 [own measurement, 6 Dec 2026, Linux]** — binary from [Godot 4.7.2-stable release](https://github.com/godotengine/godot/releases/tag/4.7.2-stable)

| Case (`godot --headless --path . …`) | Exit | Output |
|---|---|---|
| `--script ok.gd` (calls `quit(0)`) | 0 | |
| `--script` with syntax error | 1 | `SCRIPT ERROR: Parse Error…`, `Failed to load script` |
| `--check-only --script` with syntax error (also for a script extending `Node`) | 1 | same |
| `--check-only --script` on valid scripts extending `SceneTree`, `Node` or `RefCounted` | 0 | |
| `--script` that calls `quit(1)` | 1 | |
| `--script` not extending SceneTree; missing script file | 1 | `Can't load the script…` |
| `push_error(...)` then `quit()` | **0** | `ERROR: something failed` |
| Runtime error (null access) before `quit()` is reached | **hangs** (killed by 60 s timeout) | `SCRIPT ERROR: Invalid access…` |
| Same runtime error with `--quit-after 200` | **0** after 1.6 s | `SCRIPT ERROR: Invalid access…` |
| Fresh project without `.godot/`: script uses a `class_name` class | 1 | `Could not find type "Helfer"` |
| Same after `--import` | 0 | works |
| `--import` with a syntactically broken script in the project (also one with `class_name`) | **0** | no `ERROR`/`Parse` line printed |

**Mitigations**
- [official] Static typing lets GDScript catch more errors before the code runs; the typing warnings `UNTYPED_DECLARATION`, `INFERRED_DECLARATION`, `UNSAFE_PROPERTY_ACCESS`, `UNSAFE_METHOD_ACCESS`, `UNSAFE_CAST` are **disabled by default** and are enabled under Project Settings → Debug → GDScript (Advanced Settings on) — [godot-docs, static_typing.rst](https://github.com/godotengine/godot-docs/blob/master/tutorials/scripting/gdscript/static_typing.rst)
- [official] Any warning can be turned into an error in the GDScript section of Project Settings; the script then does not compile until it is fixed. Warnings are silenced per line with `@warning_ignore("name")` or per region with `@warning_ignore_start` / `@warning_ignore_restore` — [godot-docs, warning_system.rst](https://github.com/godotengine/godot-docs/blob/master/tutorials/scripting/gdscript/warning_system.rst)
- **[own measurement]** With `gdscript/warnings/untyped_declaration=2` and `gdscript/warnings/unsafe_method_access=2` in the `[debug]` section of `project.godot`, `--check-only --script` on a script with `var zahl = 5` and a call to a non-existent method on `Window` exits **1** with `Parse Error: Variable "zahl" has no static type. (Warning treated as error.)` and `The method "gibt_es_nicht()" is not present on the inferred type "Window"… (Warning treated as error.)`. With level `1` (warn) the same check prints **nothing** and exits 0; the wrong method call then only fails at runtime — [Godot 4.7.2-stable release](https://github.com/godotengine/godot/releases/tag/4.7.2-stable)
- [official] `--check-only` "only parse[s] for errors and quit[s] (use with `--script`)"; `--doctool <path>` dumps the engine API reference as XML; `--lsp-port` sets the port of the GDScript language server — [godot-docs, command_line_tutorial.rst](https://github.com/godotengine/godot-docs/blob/master/tutorials/editor/command_line_tutorial.rst)
- [community/vendor] Guides recommend a project rules file (CLAUDE.md/AGENTS.md) and Godot's built-in language server; one guide claims that with the LSP running Claude Code gets real-time error feedback "which dramatically reduces hallucinated code" (unmeasured claim from a guide site) — [claudecodeguides.com](https://claudecodeguides.com/claude-code-godot-gdscript-development-2026/)
- [community] An MCP server that bridges Godot's LSP exposes `get_diagnostics` (one file) and `scan_workspace_diagnostics` (all `.gd` files) plus console output through the debug adapter; MIT, 46 stars, needs Node.js 22+ and a running Godot with LSP on port 6005 — [ryanmazzolini/minimal-godot-mcp](https://github.com/ryanmazzolini/minimal-godot-mcp)

### Inferences
- The project's current "find script errors" command (`godot --headless --path . --quit-after 300`) only checks scripts that the main scene loads, and `--import` is not a reliable script check on 4.7.2: it exits 0 either way, printed no error line in my test, and in another 4.7.2 project printed `SCRIPT ERROR` but still exited 0 (BGLike PR 86). A loop running `--check-only --script` over every `.gd` file is the simplest complete check and works for non-SceneTree scripts too.
- Setting the typing warnings to Error is the single most effective guard against invented API names found in this research, because it moves the failure from "at runtime, exit 0" to "at parse time, exit 1". It only catches calls on values with a known static type, which is another reason to keep everything typed (the AGENTS.md rule already demands this).
- The existing plain test scripts need three additions to be trustworthy for an agent: an outer timeout (a runtime error can hang forever), a required final pass line (a `--quit-after` guard turns a hang into exit 0), and a log scan for `SCRIPT ERROR` / `ERROR:` with an allow-list for the two harmless messages already named in AGENTS.md.
- Cloud containers start from a fresh clone, so `--import` must run before any script that uses `class_name` types (measured). AGENTS.md already lists this command; it should be the mandatory first step in the container.
- A local API reference via `--doctool` (or the XML class reference in the Godot source) gives the agent an offline lookup for exact 4.7 method names without any extra service.

### Gaps
- No quantitative comparison of Claude Code, Codex, Cursor and Gemini CLI on GDScript was found; all statements about agent quality are anecdotal or vendor-made.
- The two most relevant Godot Forum threads and the DEV articles could not be opened (blocked hosts), so their concrete lists are missing.
- No source was found on documentation-lookup MCP servers for the Godot API (for example Context7 coverage of Godot 4.7); the search budget ran out before this could be checked.
- Whether exit-code behaviour on Windows equals the Linux measurements was not tested.

## 2. Godot MCP servers and editor integrations in late 2026

### Takeaway
The field is crowded and young: one popular editor-less server (Coding-Solo), several editor-plugin servers that can see and partly drive the running game (godot-ai, Beckett, Godot MCP Pro, GDAI MCP), and LSP bridges. All plugin-based servers need an open editor, so they help on the Windows PC but not in headless cloud containers; none is required for the code-and-test loop, and at least one maintainer archived his server in September 2026 recommending a plain CLI toolchain instead.

### Cited Findings

| Server | What it can do | Needs open editor | Licence / price | Maturity signals |
|---|---|---|---|---|
| **Coding-Solo/godot-mcp** | Launch editor, run/stop project, capture console output and errors, project info, create scenes, add nodes, save scenes, UID lookup and repair (Godot 4.4+). **No screenshots.** | No (drives the Godot binary) | MIT, free | 6.9k stars, 39 open issues, 60 commits; npm 0.1.1 on 30 Jan 2026; last commits 16 Apr 2026 |
| **hi-godot/godot-ai** | 46 tools / 120+ operations: build scenes, edit nodes and scripts (GDScript parse-validated and hot-reloaded), signals, UI, materials, animation; runs a scene test suite | Yes (editor plugin + local Python server, both hops authenticated) | MIT, free | 3.9k stars, 1,287 commits; **requires Godot 4.7+**; signed updates; anonymous telemetry (can be disabled) |
| **Beckett (beckettlab)** | Lite, 56 tools: `screenshot`, `play_scene`, `wait_until`, `logs_read`, `game_logs`, `get_remote_tree`, `runtime_get_property`, `validate_script`/`write_script`, undoable scene edits. Full, 92 tools: adds input simulation, UI/3D clicks, assertions, test runner | Yes (the addon itself is the MCP server; no Node or Python) | Lite MIT free; Full USD 15 one-time | 54 stars; CI on Godot 4.4.1, 4.6.3, **4.7.2** on Windows, macOS, Linux |
| **Godot MCP Pro (youichi-uda)** | 162–190 tools (README and repo text differ): editor and game screenshots, screenshot comparison, keyboard/mouse/action input and timed sequences, runtime inspection, input record/replay, test scenarios and assertions | Yes (addon + Node server over WebSocket 6505) | Proprietary; USD 15 one-time; only the addon is in the public repo | 652 stars, 89 commits; `--lite` (88 tools) and `--minimal` (35 tools) modes |
| **GDAI MCP (3ddelano)** | Editor and running-game screenshots, debugger output and script errors, create scenes/nodes/resources/scripts, node properties | Yes | Closed source ("All rights reserved"); price see below | 104 stars; Godot 4.1+; lists Cursor, Claude Desktop, VS Code, Windsurf (Claude Code not named) |
| **ryanmazzolini/minimal-godot-mcp** | GDScript diagnostics via LSP, console output via debug adapter | Yes (or headless editor) | MIT, free | 46 stars |
| **n24q02m/better-godot-mcp** | 17 composite tools on project files | No | Apache-2.0 | **Archived 13 Sep 2026**, "no longer maintained" |

- [official repo] Coding-Solo/godot-mcp: tool list, MIT, 6.9k stars, install with `claude mcp add godot -- npx @coding-solo/godot-mcp`, optional `GODOT_PATH`; no screenshot tool listed — [Coding-Solo/godot-mcp](https://github.com/Coding-Solo/godot-mcp)
- [official repo] Its commit log shows two remote-code-execution fixes in 2026: `execFile` against shell injection (27 Jan 2026) and "prevent arbitrary GDScript instantiation via add_node/create_scene" (16 Apr 2026); no commit after 16 Apr 2026 was shown — [Coding-Solo/godot-mcp commits](https://github.com/Coding-Solo/godot-mcp/commits/main)
- [official repo] godot-ai: MIT, free, Godot 4.7+, architecture MCP client → `godot-ai attach` → Python server (port 8000) → editor plugin (WebSocket 9500, loopback only), Claude Code is configured from the plugin's dock; C# is text-only — [hi-godot/godot-ai](https://github.com/hi-godot/godot-ai)
- [vendor claim] godot-ai states 21,000+ monthly active installs and 30M+ tool calls in three months, from its own telemetry — [hi-godot/godot-ai](https://github.com/hi-godot/godot-ai)
- [official repo] Beckett: zero-sidecar server inside the editor, writes `.mcp.json` on enabling, localhost-only with per-project token and read-only/allow-list modes; Lite cannot drive input or run assertions — [beckettlab/beckett-godot-mcp](https://github.com/beckettlab/beckett-godot-mcp)
- [vendor repo] Godot MCP Pro: USD 15 one-time with lifetime updates, proprietary licence, architecture and tool categories as in the table; some tools need Godot 4.6, 4.7 or 4.8 — [youichi-uda/godot-mcp-pro](https://github.com/youichi-uda/godot-mcp-pro)
- [vendor repo] GDAI MCP: capabilities as in the table; FAQ allows commercial and public projects but says **not to commit the plugin to a public game repository** — [3ddelano/gdai-mcp-plugin-godot](https://github.com/3ddelano/gdai-mcp-plugin-godot)
- [conflicting] GDAI MCP price: "USD 19 one-time on gdaimcp.com as of 7 November 2026" according to a comparison written by a company whose cofounder is GDAI's author — [Ziva blog](https://ziva.sh/blogs/ziva-vs-gdai-mcp); contradicted by a competitor's guide that lists it as free and open source — [Summer Engine blog](https://www.summerengine.com/blog/gdai-mcp-alternative.md). The vendor page itself could not be opened.
- [official repo] better-godot-mcp was archived on 13 Sep 2026; its owner recommends "the Godot editor with a GDScript CLI toolchain instead" — [n24q02m/better-godot-mcp](https://github.com/n24q02m/better-godot-mcp)
- [community] One MCP screenshot tool states that it needs a display server, not headless mode, and suggests Xvfb on Linux (excerpt) — [godot-forge on Glama](https://glama.ai/mcp/servers/gregario/godot-forge/tools/godot_screenshot)
- [community] In one project the `addons/godot_ai` plugin was one of two suspects when headless tests returned the wrong exit code; the cause was not confirmed and the other suspect (a GDExtension) was judged more likely — [Hoarbound issue 209](https://github.com/Nolavel/Hoarbound/issues/209)
- [vendor/store] Editor-side AI assistants and further MCP plugins exist on the Godot Asset Library and the Godot Asset Store (for example "GDAgent", "GodAI", "Godot MCP Toolkit", "Agent Tools", "GDMCP"); only their listing titles were seen — [Godot Asset Store: GDAgent](https://store.godotengine.org/asset/gdagent/gdagent/); [Godot Asset Library 5375](https://godotengine.org/asset-library/asset/5375)
- [official repo] The meshy MCP README notes a Windows quirk for Claude Code in general: `claude mcp add … -- npx -y …` can fail with an unknown-option error; `claude mcp add-json` works — [meshy-dev/meshy-mcp-server](https://github.com/meshy-dev/meshy-mcp-server)

### Inferences
- For Claude Code on Windows the free candidates with visual feedback are **Beckett Lite** (screenshot, play, logs, remote scene tree; no extra runtime; CI-tested on 4.7.2 and Windows) and **godot-ai** (largest and most active free project, Godot 4.7+). Coding-Solo is the most starred but offers no screenshots and has shown no commits since April 2026. This ranking is my reading of repo data, not a tested result.
- Because every plugin-based server needs an open editor, the cloud-container agent cannot use them. The shared foundation for both machines therefore stays the command line (tests, `--check-only`, screenshot script under Xvfb, see question 3); an MCP server is an optional extra for the Windows PC.
- An MCP addon lives in `addons/` of the project. In a public repo this matters: GDAI forbids committing it, Godot MCP Pro's server is not redistributable, MIT addons may be committed or git-ignored. Autostarting editor plugins can also influence headless runs (see the unconfirmed exit-code case), so tests should be re-run after installing one.
- MCP servers that can run arbitrary GDScript are a real attack surface (two RCE fixes in the most popular server within four months); localhost binding and tokens, as in Beckett and godot-ai, are the features to look for.

### Gaps
- None of the servers was installed or tested here; capabilities are taken from READMEs.
- Latest release numbers and dates were not shown on most GitHub pages; "maintained" is judged from commit counts, stars and CI statements only.
- GDAI MCP's actual price and licence text are unverified (vendor site blocked).
- Editor AI-assistant plugins (chat panels inside the editor) were not researched beyond listing names; the search budget ran out.

## 3. How can an agent verify visual and gameplay results on its own?

### Takeaway
`--headless` cannot produce a single pixel (dummy renderer; measured on 4.7.2: null image, a hang, or a crash with `--write-movie`), but a normal Godot process under **Xvfb** renders fine in a GPU-less Linux container: OpenGL/Compatibility via Mesa llvmpipe out of the box, and the project's real Forward+ renderer via Mesa lavapipe after installing `mesa-vulkan-drivers`. Viewport screenshots and `--write-movie` PNG sequences both work there, simulated input works even in `--headless`, and the agent can open the resulting PNG itself.

### Cited Findings

**Official behaviour**
- [official] `--headless` is shorthand for `--display-driver headless --audio-driver Dummy`, "useful for servers and with `--script`"; for exporting it is required on platforms without GPU access such as CI — [godot-docs, command_line_tutorial.rst](https://github.com/godotengine/godot-docs/blob/master/tutorials/editor/command_line_tutorial.rst)
- [official] `--write-movie <file>` records in non-real-time: frame pacing is identical on any hardware, slower machines just take longer. Formats: OGV (editor builds only), AVI, or a PNG sequence plus WAV. It forces `--fixed-fps`; `--quit-after N` stops after N frames; `--resolution WxH` sets the window size, which is clamped to the display resolution. Relative output paths resolve against the project folder. The page says nothing about `--headless` or GPU-less machines — [godot-docs, creating_movies.rst](https://github.com/godotengine/godot-docs/blob/master/tutorials/animation/creating_movies.rst)

**Community reports (conflicting)**
- [community] Headless mode uses a dummy renderer, so the viewport has no image; the working recipe is `xvfb-run -a godot --path .` with a script that waits for `frame_post_draw` and then reads the root viewport texture (excerpt) — [Open Red Software blog](https://www.openredsoftware.com/blog/godot-screenshot-command-line/)
- [community] One blog claims the opposite, that headless Godot "still renders internally" and the frame can be read back from the viewport (excerpt) — [nanlives.com blog](https://www.nanlives.com/blog/headless-godot-screenshots-for-agents); **contradicted by my measurement on 4.7.2** below
- [community] A project plan (18 Sep 2026) fixes "Xvfb + OpenGL renderer + `Viewport.get_texture().get_image()` or Movie Maker PNG output" as the required approach, states that true `--headless` cannot capture pixels, and rejects Vulkan/lavapipe on Xvfb as default CI for "complexity" (plan only, no test results) — [fragr PR 30](https://github.com/blisspixel/fragr/pull/30)
- [community] Waiting a single frame is often not enough; several frames are needed so lighting and effects finish (excerpt) — [Open Red Software blog](https://www.openredsoftware.com/blog/godot-screenshot-command-line/)

**[own measurement, 6 Dec 2026]** Godot 4.7.2 official Linux build, Ubuntu 24.04 container without GPU, test scene with one lit box, 640×360 — binary from [Godot 4.7.2-stable release](https://github.com/godotengine/godot/releases/tag/4.7.2-stable)

| Setup | Result |
|---|---|
| `godot --headless`, script awaits `RenderingServer.frame_post_draw` | Never returns; killed by 60 s timeout |
| `godot --headless`, `root.get_texture().get_image()` | `ERROR: Parameter "t" is null` (dummy texture storage); image is null. `DisplayServer.get_name()` is `headless` although the rendering method still reports `forward_plus` |
| `godot --headless --write-movie f.png` | Crash with signal 11 (exit 134) |
| `xvfb-run -a godot --rendering-driver opengl3` | Works: "OpenGL API 4.5 … Compatibility … llvmpipe"; PNG saved; whole run 0.5 s |
| `xvfb-run -a godot` (project set to Forward+, no Vulkan driver installed) | Works but **silently changes renderer**: "Required Vulkan instance extension VK_KHR_surface not found" → "switching to OpenGL 3"; picture is Compatibility, exit 0. Passing `--rendering-method forward_plus --rendering-driver vulkan` falls back the same way |
| Same after `apt-get update && apt-get install mesa-vulkan-drivers` | **Forward+ renders**: "Vulkan 1.4.318 - Forward+ - … llvmpipe"; PNG saved; whole run 6.4 s |
| `xvfb-run -a godot --write-movie f.png --fixed-fps 30 --quit-after 60` (Forward+ on lavapipe) | 60 PNG frames + WAV in 1.8 s; AVI output also works |
| Agent reads the PNG | The saved screenshot opened in the agent's image reader and showed the lit red box |
| Input in `--headless`: `Input.action_press("ui_accept")`; `Input.parse_input_event(InputEventKey SPACE)` | `Input.is_action_pressed("ui_accept")` true in both cases, `Input.is_key_pressed(KEY_SPACE)` true |

The screenshot code used: wait five `process_frame`s, `await RenderingServer.frame_post_draw`, then `get_viewport().get_texture().get_image().save_png(path)`; the output path was passed after `--` and read with `OS.get_cmdline_user_args()`.

**Input simulation and visual comparison in tools**
- [official repo] GdUnit4's scene runner simulates mouse clicks and movement, keyboard, touch and input actions and can wait for signals or return values — [godot-gdunit-labs/gdUnit4](https://github.com/godot-gdunit-labs/gdUnit4)
- [official repo] GdUnit4 v6.2.3 (1 Nov, year not shown) fixed "a scene runner that delivered input events twice"; the GitHub Action's `headless` input, which runs without a virtual display, needs GdUnit4 v7 or newer — [gdUnit4 releases](https://github.com/godot-gdunit-labs/gdUnit4/releases); [gdUnit4-action](https://github.com/godot-gdunit-labs/gdUnit4-action)
- [community] A GdUnit4Net discussion mentions problems running Godot in headless mode because of input handling, which is why people use Xvfb (excerpt) — [gdUnit4Net discussion 350](https://github.com/godot-gdunit-labs/gdUnit4Net/discussions/350)
- [official repo] GUT 9.6.0 can double engine singletons such as `Input`, `Time` and `OS` — [GUT releases](https://github.com/bitwes/Gut/releases)
- [vendor repo] Godot MCP Pro offers multi-frame capture, frame recording, screenshot comparison and input record/replay in the running game — [youichi-uda/godot-mcp-pro](https://github.com/youichi-uda/godot-mcp-pro)
- [community] For 3D assets, an open pipeline compares headless Blender renders of six views with silhouette IoU ≥ 0.97 and SSIM ≥ 0.90 as pass thresholds; another project gates generated models on silhouette IoU against the concept turnaround views and renders each model in Godot under fog, white and red light — [3d-asset-pipeline](https://github.com/adityaaviero47/3d-asset-pipeline); [silent_water issue 222](https://github.com/tsebens/silent_water/issues/222)

### Inferences
- What works without a display: all game logic, physics stepped by the main loop, simulated input, tests. What does not: anything that reads pixels. For pixels the agent needs Xvfb on Linux or simply the real desktop on Windows.
- A screenshot taken under plain Xvfb does not show the Forward+ picture unless a Vulkan software driver is installed; the fallback only prints a warning. A check script should assert `RenderingServer.get_current_rendering_method()` so that a silent fallback is noticed.
- Forward+ on lavapipe took about twelve times longer than Compatibility on llvmpipe for a trivial scene (6.4 s versus 0.5 s for the whole run, mostly start-up). Real scenes with Forward+ effects will be much slower on a CPU rasteriser; this was not measured. `--write-movie` suits that case because it is non-real-time and the result does not depend on speed.
- Fixed seed plus `--fixed-fps` plus scripted input gives reproducible scenes, so "play 10 seconds of the combat probe with scripted input and take three screenshots" is a realistic self-check for the agent on both machines.
- Classic visual regression with stored reference images conflicts with the project rule that images never enter git. The agent looking at the screenshot itself, plus numeric checks (node positions, health values, counts read from the scene tree), fits the project better than golden images.

### Gaps
- Nothing was measured on Windows; there the agent would use the real GPU and a visible or minimised window.
- No measurement of a realistic Forward+ scene (shadows, fog, many meshes) on lavapipe; render time and correctness are unknown.
- No source was found on running Godot rendering with GPU acceleration in cloud containers; I did not research EGL/GPU pass-through.
- Feel of combat (timing, impact) cannot be judged from screenshots; no source claimed otherwise.

## 4. Testing and code quality for Godot 4.7

### Takeaway
Both test frameworks support Godot 4.7 in late 2026 (GUT 9.7.1; GdUnit4 v6.2.x) and are MIT-licensed; GdUnit4 has the richer scene and input tooling, GUT the simpler GDScript-only profile. For formatting and linting, the Python `gdtoolkit` has apparently not had a release for the 4.6/4.7 language level, while GDQuest's Rust formatter now also lints; plain headless scripts stay viable if wrapped as described in question 1.

### Cited Findings

**Engine versions**
- [official] Godot releases shown on GitHub: 4.7-stable (18 Jun), 4.7.1 (14 Jul), **4.7.2-stable (18 Aug, tagged "Latest")**, 3.6.3 (22 Aug); no 4.8 release is listed (the page shows no years; 2026 is inferred from today's date and from 4.8 development builds being reported in October 2026) — [godotengine/godot releases](https://github.com/godotengine/godot/releases)
- [community] Godot 4.8 development builds exist: GdUnit4's CI used "Godot v4.8.dev7" in its 7 Oct release and a project reported against "4.8-dev6" on 9 Oct 2026 — [gdUnit4 releases](https://github.com/godot-gdunit-labs/gdUnit4/releases); [Hoarbound issue 209](https://github.com/Nolavel/Hoarbound/issues/209)

**GUT**
- [official repo] MIT, 2.8k stars. GUT 9.7.1 (branch `godot_4_7`) is for Godot 4.7.x; `main` targets 4.6.x. Features: full and partial doubles, stubbing, spies, parameterised tests, inner test classes, command-line runner, JUnit XML export — [bitwes/Gut](https://github.com/bitwes/Gut)
- [official repo] Releases: 9.7.0 on 19 Jun for Godot 4.7 (breaking: doubles return a typed default instead of `null`), 9.7.1 on 10 Jul (fixes for double generation). 9.6.0 added `assert_push_warning`, singleton doubling and stricter `assert_push_error` / `assert_engine_error`; 9.5.0 added engine-error detection and asserts (years not shown; 2026 inferred from the Godot 4.7 date) — [GUT releases](https://github.com/bitwes/Gut/releases)

**GdUnit4**
- [official repo] MIT, about 1.3k stars. Compatibility table: v6.2.x supports Godot 4.5, 4.6 and 4.7 (4.7 and 4.7.1 are named; 4.7.2 is not), `master` (v7.0.0) supports 4.7 only. Features: scene runner with input simulation, mocks and spies, fuzzing, HTML and JUnit reports, C# through GdUnit4Net — [godot-gdunit-labs/gdUnit4](https://github.com/godot-gdunit-labs/gdUnit4)
- [official repo] Latest release v6.2.3 on 1 Nov (fixes a font-size error on a fresh Godot 4.7 editor, parameterised-test issues, double-delivered input events); v6.1.3 reports test-script parse errors during CLI discovery — [gdUnit4 releases](https://github.com/godot-gdunit-labs/gdUnit4/releases)
- [official repo] GitHub Action `godot-gdunit-labs/gdUnit4-action@v1` with inputs `godot-version`, `paths`, `timeout` (default 10 min), report upload, `warnings-as-errors`; MIT — [gdUnit4-action](https://github.com/godot-gdunit-labs/gdUnit4-action)
- [community, outdated] A March 2024 Reddit post reported GUT running all tests in 2–3 s versus 20 s for GdUnit4 and GUT needing a non-headless start; both points predate the current versions — [Reddit mirror](https://axebps-redlib.hf.space/r/godot/comments/1bbf4fb/ive_recently_started_migrating_all_my_unit_tests)

**Plain headless scripts**
- [own measurement] See the exit-code table in question 1: `quit(1)` gives exit 1 and parse errors give exit 1, but `push_error` gives 0, a runtime error hangs, and `--quit-after` converts that hang into exit 0 — [Godot 4.7.2-stable release](https://github.com/godotengine/godot/releases/tag/4.7.2-stable)
- [community] Projects that keep plain scripts gate on exit code **and** log tokens (`SCRIPT ERROR`, `Failed to load script`, `ERROR:`) and require one explicit result line per suite — [BGLike PR 86](https://github.com/minjunkim-dev/BGLike/pull/86); [Hoarbound issue 209](https://github.com/Nolavel/Hoarbound/issues/209); [godot_template issue 9](https://github.com/brueningmax/godot_template/issues/9)

**Linters and formatters**
- [official repo] gdtoolkit (Scony): `gdparse`, `gdlint`, `gdformat`, `gdradon`; MIT; 1.6k stars; install with `pip3 install "gdtoolkit==4.*"`; ships pre-commit hooks and a GitHub Action — [Scony/godot-gdscript-toolkit](https://github.com/Scony/godot-gdscript-toolkit)
- [official repo] Its newest release shown is 4.5.0 on "09 Oct" (adds `@abstract` and variadic functions, which are Godot 4.5 language features); before it 4.3.4 on "29 Jun". No release mentioning Godot 4.6 or 4.7 is listed; the page shows no years — [gdtoolkit releases](https://github.com/Scony/godot-gdscript-toolkit/releases)
- [official repo] GDQuest GDScript-formatter: Rust binary on the Tree-sitter GDScript parser, prebuilt for Windows, macOS, Linux (also Scoop and WinGet); MIT; 500 stars. `--check` exits 1 when files need changes, `lint` subcommand with about 19 rules, `--reorder-code`, `--verify-structure` safety check, EditorConfig support; the README warns that edge cases may still be handled incorrectly — [GDQuest/GDScript-formatter](https://github.com/GDQuest/GDScript-formatter)
- [vendor/store] The GDQuest formatter's store listing shows a changelog entry dated 25 Sep 2026 (excerpt) — [Godot Asset Store listing](https://store.godotengine.org/asset/gdquest/gdscript-formatter/)

**Language server outside the editor**
- [official] `--lsp-port <port>` and `--dap-port <port>` set the ports of the GDScript language server and debug adapter — [godot-docs, command_line_tutorial.rst](https://github.com/godotengine/godot-docs/blob/master/tutorials/editor/command_line_tutorial.rst)
- [community] Bridges start the editor without a window as `godot --editor --headless --lsp-port 6005`; Godot's LSP speaks TCP while Claude Code's plugin system expects stdio, so a small bridge translates (excerpts) — [gdscript-lsp plugin on claudepluginhub](https://claudepluginhub.com/plugins/bognari-gdscript-lsp); [minimal-godot-mcp](https://github.com/ryanmazzolini/minimal-godot-mcp)
- [community] The best-known collection of LSP plugins for Claude Code contains no GDScript entry; it notes that Claude Code v2.0.69–2.0.x had a race condition breaking LSP integration, fixed in v2.1.0+ — [boostvolt/claude-code-lsps](https://github.com/boostvolt/claude-code-lsps)

**GitHub Actions**
- [official repo] `chickensoft-games/setup-godot@v2`: installs Godot 4.x on Linux, Windows and macOS runners, caches it, optional export templates; MIT. `use-dotnet` **defaults to true**, so a GDScript project sets it to false — [chickensoft-games/setup-godot](https://github.com/chickensoft-games/setup-godot)
- [community] setup-godot rejects two-part versions such as `4.3` with "Invalid version"; three-part strings are required. CI must run an import first because the class cache is not in git — [ci-helpers PR 187](https://github.com/nikolareljin/ci-helpers/pull/187)
- [official repo] `abarichello/godot-ci` is a Docker image with templates for exporting Godot games in GitHub and GitLab CI; MIT, 1.2k stars; a 4.7 tag was not confirmed on the page — [abarichello/godot-ci](https://github.com/abarichello/godot-ci)

### Inferences
- The project's plain scripts are the simplest robust choice while tests are few and pure-logic (the simulation in `sim/`). A framework pays off when tests need scene driving, input sequences, waiting on signals or doubles; then GdUnit4's scene runner covers more out of the box, GUT is the lighter addon. Both add an `addons/` folder that the agent must not edit.
- Either framework, like the plain scripts, still needs the outer timeout and log scan; a framework does not remove Godot's exit-code behaviour.
- For Godot 4.7 syntax, `godot --check-only` is the only checker guaranteed to match the engine's parser. gdtoolkit may reject or mis-format newer syntax if its last release indeed dates from the 4.5 era (inferred from its feature list, not confirmed). The GDQuest formatter is a single binary that works identically on Windows and Linux, which suits the two-machine setup; its own README still advises caution.
- CI on GitHub is optional for a solo developer whose agent already runs the checks before each commit; if added, the minimal workflow is setup-godot (`version: 4.7.2`, `use-dotnet: false`) → `--import` → check-only loop → tests → short simulation.

### Gaps
- GUT's and GdUnit4's exact command lines and behaviour under `--headless` on 4.7.2 were not tested here.
- The year of gdtoolkit's 4.5.0 release and its behaviour on Godot 4.7 syntax are unverified.
- The latest version number of the GDQuest formatter is unconfirmed (README example uses 0.21.0 as a placeholder).
- No source compared test-run speed of GUT and GdUnit4 on current versions.

## 5. Blender automation by AI: Blender state, MCP servers, headless clean-up scripts, reliability

### Takeaway
Blender 5.2 LTS (July 2026, supported to July 2028) is the stable base; an official but experimental Blender Lab MCP server exists next to the large community "MCP for Blender". Reports from 2026 show agents writing reliable headless `bpy` scripts for **static** meshes (weld, decimate, rescale, origin, export, validate), while every pipeline found either excludes or does not cover rigged, animated characters, which is exactly the hard part of the planned enemy pipeline.

### Cited Findings

**Blender versions and glTF**
- [official, excerpt] Blender 5.2 LTS was released on 14 July 2026 and is supported until July 2028 — [blender.org, Blender 5.2 LTS](https://www.blender.org/releases/5-2/)
- [community] In 5.2 the glTF exporter gained point-cloud export and meshopt compression extensions (excerpts from secondary sources; which article made the point-cloud statement is not verified, and the official glTF release notes were not opened) — [Phoronix](https://www.phoronix.com/news/Blender-5.2-Released); [Cinevva guide](https://app.cinevva.com/guides/blender-5-for-game-artists)
- [community] Blender 5.3 is already referenced by third-party projects in late 2026: MCP for Blender needs 5.3+ for one feature and an asset pipeline installs "Blender 5.3 as a Python module (`bpy`)" — [ahujasid/blender-mcp](https://github.com/ahujasid/blender-mcp); [3d-asset-pipeline](https://github.com/adityaaviero47/3d-asset-pipeline)
- [community] Projects in November 2026 pin either Blender 5.2 (`blender-5.2`) or Blender 4.5 LTS for headless clean-up — [orrery PR 90](https://github.com/seanGSISG/orrery/pull/90); [silent_water issue 222](https://github.com/tsebens/silent_water/issues/222)

**Official Blender Lab MCP server** (all via secondary write-ups; blender.org was not reachable)
- [official, excerpt] The server is published by Blender Lab, lives at projects.blender.org/lab/blender_mcp, requires Blender 5.1 or newer plus an add-on (v1.0.3 of 11 Sep 2026), and is aimed at analysis, debugging and scripting rather than generating art — [StraySpark comparison](https://www.strayspark.studio/blog/official-blender-mcp-server-comparison-2026); [MCP Playground](https://mcpplaygroundonline.com/blog/blender-mcp-server)
- [official, excerpt] Claude's connector directory lists the Blender Lab connector, added April 2026 — [claude.com connectors](https://claude.com/connectors/blender)
- [community] Tools include `execute_blender_code` (runs Python in the connected Blender), `execute_blender_code_for_cli` (runs it in a background Blender process), file summaries, missing-file reports, Python API documentation lookup and window screenshots; reviews disagree on the tool count — [Voyager blog](https://voyager.so/blog/blender-mcp); [mcp.film overview](https://mcp.film/apps/blender/)
- [community] It runs model-written Python "without any guards"; Blender recommends a virtual machine or a system without sensitive data; it is labelled experimental and has no asset library — [ChatForest review](https://chatforest.com/reviews/blender-mcp-server/); [StraySpark comparison](https://www.strayspark.studio/blog/official-blender-mcp-server-comparison-2026)

**Community server "MCP for Blender" (formerly blender-mcp)**
- [official repo] 37.6k stars; renamed to avoid confusion with the official server; PyPI package `mcp-for-blender`; GPL-3.0-or-later since v2.4.0 (MIT up to 2.3.4); Blender 3.0+. Tools: `execute_blender_code`, `look` (viewport, multi-angle, wireframe views and renders), `get_scene_info`, `generate_3d` (Tripo, Hunyuan3D, Hyper3D Rodin, Meshy), asset search and import (Poly Haven, Sketchfab, Poly Pizza). Install for Claude Code: `claude mcp add blender uvx mcp-for-blender` — [ahujasid/blender-mcp](https://github.com/ahujasid/blender-mcp)
- [official repo] Security and Windows notes: arbitrary Python execution, unauthenticated local socket, optional safe mode `BLENDER_MCP_SAFE_MODE=1`; on Windows `spawn uvx ENOENT` when the client does not inherit PATH, and Smart App Control can block the executable (work-around via `py -m blender_mcp`); telemetry can be disabled — [ahujasid/blender-mcp](https://github.com/ahujasid/blender-mcp)

**Headless scripts in real projects**
- [community] Working invocation from a November 2026 project: `blender-5.2 -b --factory-startup -noaudio --python-exit-code 1 --python tools/blender/prop_cleanup.py -- <source> <staged>`. The script welds and decimates to a triangle budget, scales to a target height, sets the origin at the base centre and writes a GLB, which is checked with the Khronos glTF validator before being moved into place; 31 tests run in headless Blender — [orrery PR 90](https://github.com/seanGSISG/orrery/pull/90)
- [community] Review of that agent-built tool chain needed three rounds and found, among others, shell injection in a recipe, **mesh distortion from joining objects**, false success without a model URL and wrong face winding on mirrored parts — [orrery PR 90](https://github.com/seanGSISG/orrery/pull/90)
- [community] An open `bpy` pipeline audits and cleans meshes (apply rotation and scale, merge duplicates, dissolve degenerate faces, delete loose geometry, recalculate normals), caps textures per LOD, exports GLB (+Y up, metres) and validates it; about 11.2 s per asset on two CPU cores; duplicate vertices fell from 643,777 to 30 over 36 sample assets. Stated limit: "Cleanup flattens the node hierarchy, so **animated and skinned assets need a different path**" — [3d-asset-pipeline](https://github.com/adityaaviero47/3d-asset-pipeline)
- [community] Decimate reduced a 1.47-million-triangle Tripo model to 5,000 triangles in about 8–12 s while keeping UVs, run as `blender -b -P decimate.py` (excerpt) — [Voyager blog, AI retopology](https://voyager.so/blog/ai-retopology)
- [vendor] Meshy's clean-up guide: apply modifiers before export, keep unit scale 1.0, +Y up; for Godot use glTF or FBX with transforms applied and baked textures (excerpt) — [Meshy help centre](https://help.meshy.ai/en/articles/16100257-meshy-to-blender-cleanup-workflow)
- [community] A Godot project found that an agent hand-building models from primitives in Blender scripts "can't produce the organic creatures" the game needs and switched to image-to-3D services with scripted Blender clean-up and automatic gates (triangle count, bounding box, loose parts, non-manifold geometry, silhouette IoU). This is an approved plan of 21 Nov 2026 without reported results — [silent_water issue 222](https://github.com/tsebens/silent_water/issues/222)

**Godot side of the hand-over**
- [official] Retargeting is configured in the advanced import dialog on the Skeleton3D node with a BoneMap and `SkeletonProfileHumanoid`; auto-mapping works by name pattern (common English bone names work best) and wrong mappings only show as coloured warnings. The reference pose is a T-pose facing +Z; "Overwrite Axis" is called the most important option for sharing animations in Godot 4; "Fix Silhouette" is for A-pose models; shared AnimationLibrary resources need the "Remove Tracks" options — [godot-docs, retargeting_3d_skeletons.rst](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/retargeting_3d_skeletons.rst)

### Inferences
- Agents are demonstrably good at producing the mechanical, checkable part of clean-up as headless scripts: transforms, decimation, scale, origin, texture size, export, validation. These scripts run the same on Windows and Linux and need no MCP server.
- No 2026 report was found of an agent reliably automating the rig-specific steps the task names (rename bones, fix rest pose). One pipeline explicitly excludes skinned assets and one review found mesh distortion from a simple join. These steps are therefore the main risk for the four-hour target and should be proven by hand once (plan step 2) before automation is attempted.
- Bone renaming is deterministic once a mapping table for Meshy and Tripo skeletons exists, and Godot's BoneMap can do the mapping at import; fixing a rest pose in Blender is the fragile part. The first thing to try is doing as little as possible in Blender for rigged models and letting Godot's import options do the retargeting.
- An MCP server for Blender is useful for interactive inspection ("look at this model") on the Windows PC; for batch work a script file that stays in the repo is more reproducible and reviewable. Both MCP servers execute arbitrary Python, so the official advice to isolate them applies.
- Blender 5.2 LTS is the conservative pin for scripts; if Blender 5.3 is installed, the script should state the version it was tested with because `bpy` operators change between releases.

### Gaps
- No experience report on agent-driven clean-up of **rigged** Meshy/Tripo characters (bone names, rest pose, weights) was found.
- Official details of the Blender Lab MCP server and the 5.2 glTF notes are unverified against blender.org.
- Whether Blender 5.3 has been released as stable, and when, was not confirmed.
- Nothing here was run in Blender; no measurement of script reliability.

## 6. Scripted asset generation: APIs, MCP servers, cost per asset, local ComfyUI

### Takeaway
Meshy and Tripo both offer documented APIs with rigging and animation and cost roughly USD 0.3–1 per textured, rigged character in credits, so API cost is negligible against the four-hour time budget; Rodin is reachable through fal.ai at USD 0.40 per model, and Higgsfield has both a pay-per-use API and an MCP server. Local ComfyUI generation looks unattractive for this project: the open models need 24–29 GB of VRAM, produce no rigs, and Hunyuan3D-2.1's licence excludes the EU, UK and South Korea.

### Cited Findings

**Meshy**
- [official repo] Meshy's own MCP server (MIT, 29 tools) covers text-to-3D, image-to-3D, multi-image-to-3D, `meshy_rig`, `meshy_animate`, `meshy_text_to_motion`, `meshy_remesh`, `meshy_retexture`. Credit costs listed: image-to-3D on Meshy 7.1 is 20 for the mesh plus 10 for 2K/4K texture (30 total; 35 with 8K), Meshy 6 Lite 5 (15 with 2K texture), rig 5, animate 3 per action, text-to-motion 10 or 3, remesh 5, retexture 10 — [meshy-dev/meshy-mcp-server](https://github.com/meshy-dev/meshy-mcp-server)
- [official repo] A local API key (`msy_…`) "requires Pro plan or above"; a hosted MCP server works with any plan including free via OAuth. Claude Code install: `claude mcp add-json meshy '{"command":"npx","args":["-y","@meshy-ai/meshy-mcp-server"],"env":{"MESHY_API_KEY":"…"}}'` — [meshy-dev/meshy-mcp-server](https://github.com/meshy-dev/meshy-mcp-server)
- [official, excerpt] The API uses prepaid credits bought in the subscription settings; rigging 5 credits per request, animation 3 per action, remesh 5 — [Meshy API pricing](https://docs.meshy.ai/api/pricing)
- [community] Pro is listed at USD 20 per month (USD 16 on annual billing) with 1,000 credits, about USD 0.02 per credit; Studio about USD 0.013 per credit (third-party sites, not confirmed on Meshy's page) — [StackSheriff](https://stacksheriff.com/ai-tools/meshy-ai-pricing/); [GamsGo](https://www.gamsgo.com/blog/meshy-ai-cost)

**Tripo**
- [vendor listing] Tripo's API on AWS Marketplace: prepaid credit packs; a 3D generation task uses roughly 10–20 credits, texturing 10–30, segmentation 40–50, auto-rig animation about 25 per task (excerpt) — [AWS Marketplace](https://aws.amazon.com/marketplace/pp/prodview-hwlbvx7vubh7c)
- [official, excerpt] Web-app credits are not API credits — [Tripo help](https://www.tripo3d.ai/help/credit/how-do-credits-work)
- [community, competitor] Tripo developer pricing cited as 1 credit = USD 0.01, image-to-3D 20 credits (30 textured); a textured model about USD 0.20–0.30 on Tripo versus about USD 0.60 on Meshy (October 2026, written by a competing service) — [ModelsLab](https://modelslab.com/meshy-api-alternative)
- [community, competitor] Price check of 1 Nov 2026: Tripo Pro USD 20 per month with 3,000 credits versus Meshy Pro with 1,000 (excerpt) — [3D AI Studio comparison](https://www.3daistudio.com/3d-generator-ai-comparison-alternatives-guide/ai-3d-generator-pricing-compared)
- [community] All3DP (December 2026): high-detail generation plus repair costs USD 0.27 on Tripo and USD 0.70 on Meshy (excerpt) — [All3DP](https://all3dp.com/4/free-to-generate-pay-to-print-the-real-cost-of-ai-3d-modeling/)
- [official repo] `tripo-mcp` is alpha, MIT, 8 commits, and works only through the Tripo Blender add-on — [VAST-AI-Research/tripo-mcp](https://github.com/VAST-AI-Research/tripo-mcp)
- [community] A November 2026 project calls the Tripo API directly from its own script (image-to-model and multiview-to-model with back/left/right views, model options P1/P2/H, texture model `v3.5-20260815`), with a spend cap of USD 5 per run, a `--yes` flag for paid calls and a spend ledger; its author checked Tripo's commercial-use terms — [orrery PR 90](https://github.com/seanGSISG/orrery/pull/90)

**Rodin / Hyper3D, fal.ai and others**
- [vendor, excerpt] On fal.ai, Rodin V2.5 image-to-3D costs USD 0.40 per generation, USD 0.80 at the Extreme-High tier, plus USD 0.80 for the HighPack add-on; the fast text-to-3D endpoint costs USD 0.10 — [fal.ai Rodin V2.5](https://fal.ai/models/fal-ai/hyper3d/rodin/v2.5/llms.txt); [fal.ai Rodin fast text-to-3D](https://fal.ai/models/fal-ai/hyper3d/rodin/v2.5/text-to-3d/fast/llms.txt)
- [community] One Godot project plans image providers OpenAI GPT Image, Google Nano Banana and fal.ai (FLUX, Seedream, Recraft), and 3D routes Tripo, Meshy, Rodin and TRELLIS.2 via fal; it generates four orthographic views at 2048 px from a locked concept before going to 3D — [silent_water issue 222](https://github.com/tsebens/silent_water/issues/222)

**Higgsfield**
- [vendor, excerpt] The Higgsfield API is a separate pay-per-use product with its own dollar balance; a subscription on higgsfield.ai neither grants API access nor changes API prices — [Higgsfield blog, API](https://higgsfield.ai/blog/higgsfield-api); [Higgsfield help centre](https://higgsfield.ai/creator-hub/help-center/integrations/what-is-the-higgsfield-api)
- [community] The Higgsfield MCP server (`mcp.higgsfield.ai`, OAuth, no API key) spends the credits of the existing plan; "Unlimited" models are reportedly not available through MCP, and one source says the free plan cannot use it. Third-party plan prices conflict (Starter USD 15 or 19, Plus USD 39 or 47, Ultra USD 99 per month) — [Activepieces guide](https://www.activepieces.com/blog/higgsfield-mcp-credit-cost-by-model-2026-guide.md); [PicassoIA blog](https://blog.picassoia.com/higgsfield-ai-pricing-api-mcp-and-free-plan)

**Local open models**
- [official repo, older than 2026] Hunyuan3D-2.1 (released 13 June 2025): about 10 GB VRAM for shape, 21 GB for texture, 29 GB for both; output is mesh plus PBR texture, no rigging mentioned; ComfyUI only through a third-party node — [Tencent-Hunyuan/Hunyuan3D-2.1](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1)
- [official licence] The Hunyuan 3D 2.1 Community License "does not apply in the European Union, United Kingdom and South Korea"; use outside the licensed territory is "unlicensed and unauthorized" — [Hunyuan3D-2.1 LICENSE](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1/blob/main/LICENSE)
- [official repo] TRELLIS.2 (Microsoft): MIT, image to textured PBR mesh (GLB), needs an NVIDIA GPU with at least 24 GB, tested only on Linux; no rigging mentioned — [microsoft/TRELLIS.2](https://github.com/microsoft/TRELLIS.2)

### Inferences
- Rough cost of one rigged, textured enemy with six animations on Meshy's API: 30 + 5 + 6 × 3 = 53 credits, about USD 1 at the third-party figure of USD 0.02 per credit. On Tripo, 20–30 credits for the textured model plus about 25 for rig and animation is roughly USD 0.50 at USD 0.01 per credit. Both are estimates built from partly unofficial prices; several retries per enemy still stay in the low single-digit dollar range.
- Since Meshy needs a Pro plan for an API key and Tripo sells API credits separately from web credits, the fixed monthly cost (about USD 20) matters more than the per-asset cost for a hobby project.
- The pattern used by two independent projects in November 2026 fits Hellbound: a small own command-line tool that calls the provider API, with a spend cap, an explicit confirmation flag for paid calls, a manifest recording provider, model version and licence per asset, and mocked providers in tests. API keys stay in environment variables, matching AGENTS.md.
- Local generation through ComfyUI is not worth it here: hardware need (24–29 GB VRAM), no rig output, Linux-only testing for TRELLIS.2, and a licence barrier for Hunyuan3D if the developer lives in the EU, UK or South Korea. Hosted APIs provide the same open models (for example via fal.ai) without the setup.
- Higgsfield's MCP route uses plan credits and the API route a separate balance, so scripted batch generation of character sheets needs a decision on which of the two to pay for.

### Gaps
- Tripo's official API rate card, Rodin's own API pricing, Replicate's 3D offers and fal.ai prices for models other than Rodin were not obtained (search budget exhausted; vendor docs blocked).
- Meshy's official dollar price per API credit was not confirmed on Meshy's own pages.
- Higgsfield's per-image API price and its current plan prices are unverified.
- No source compared rig quality of Meshy versus Tripo output for Godot humanoid retargeting.
- ComfyUI itself (current version, 3D node packs, image workflows) was not researched; the conclusion rests on the two model repositories only.

## 7. Project-structure practices that make a Godot project agent-friendly

### Takeaway
Sources agree on a short list: keep everything in text formats the agent can read, let the editor (not the agent) move, rename and duplicate files so UIDs and import settings survive, never hand-write UIDs, keep generated folders out of git, and give the agent command-line checks instead of asking it to edit complex scenes blind. The existing Hellbound rules (typed code, central value files, simulation without nodes, seed-driven randomness) already match what these sources recommend.

### Cited Findings
- [community] Godot's text-based project files are the main reason agents cope well: the agent can read scenes and resources directly; documentation of core classes and conventions in the rules file lets it check its assumptions (excerpt) — [Hacker News, vblanco comments](https://news.ycombinator.com/threads?id=vblanco)
- [community] Architecture guideline: keep scripts and assets close to the scenes that use them, and "move, rename or delete files only in Godot's FileSystem dock" so references do not break — [depuschm/architecture-guidelines](https://github.com/depuschm/architecture-guidelines/blob/main/specific/godot/project-structure.md)
- [official, issue tracker] Files moved or copied outside the editor without their `.uid`/`.import` companions get new UIDs; duplicating inside the editor assigns new UIDs correctly — [godot-docs issue 11216](https://github.com/godotengine/godot-docs/issues/11216)
- [official] `.uid` files belong in version control together with the script or shader they describe — [Godot blog, UID changes in 4.4](https://godotengine.org/article/uid-changes-coming-to-godot-4-4/)
- [community] The `.godot/` folder is generated and can be rebuilt as long as the `.import` files remain; `.import` files should be versioned because a missing one is recreated with default settings (excerpt) — [rie blog, Godot import process](https://rie.codeberg.page/blog/asset_import/)
- [community] The class-name cache inside `.godot/` is not versioned, so a fresh checkout needs an import run before scripts that use `class_name` parse — [ci-helpers PR 187](https://github.com/nikolareljin/ci-helpers/pull/187); confirmed on 4.7.2 by own measurement — [Godot 4.7.2-stable release](https://github.com/godotengine/godot/releases/tag/4.7.2-stable)
- [community] UID values must be random and unique per resource path; agents should generate them with a tool, never invent readable ones (excerpt) — [lobehub skill "generate-godot-uids"](https://lobehub.com/skills/fractaal-fractal-ai-generate-godot-uids)
- [community] UID conflicts after git merges show up in `.uid` files and in every `.tscn`/`.tres` that references them (excerpt) — [Bugnet blog](https://bugnet.io/blog/fix-godot-resource-uid-conflict-after-merge)
- [community] File names should be snake_case and matched exactly: a wrongly capitalised `load()` path works in the editor on Windows but fails in an exported build (excerpt) — [godotlearning.com](https://godotlearning.com/blog/godot-project-structure-beginners)
- [community] A Python library parses and rewrites `.tscn`/`.tres` files and can verify that all scenes of a project re-serialise correctly; its README examples still use the Godot 3 file format (`format=2`) and do not mention UIDs, so Godot 4.7 suitability is unproven — [stevearc/godot_parser](https://github.com/stevearc/godot_parser)
- [community] Much behaviour sits in scenes rather than scripts (signal connections, layout, simple animations), which agents track poorly (excerpt) — [DEV, winstonyallow](https://dev.to/winstonyallow/godot-engine-tscn-lfb)
- [community] Split work into small tasks rather than having the agent understand the whole game in one conversation; keep written design documents because the agent infers intent from neighbouring code (excerpts; attribution to the exact page not verified) — [itch.io devlog](https://russperry.itch.io/the-mormon-trail-rpg/devlog/1133249/dec-26-devlog); [DEV, datadeer](https://dev.to/datadeer/part-1-building-an-rts-in-godot-what-if-claude-writes-all-code-49f9)
- [official] Retargeting and other import options are set in the advanced import dialog of the editor; bone-mapping problems are shown there as coloured warnings — [godot-docs, retargeting_3d_skeletons.rst](https://github.com/godotengine/godot-docs/blob/master/tutorials/assets_pipeline/retargeting_3d_skeletons.rst)
- [community] The maintainer of an archived Godot MCP server recommends the Godot editor plus a GDScript command-line toolchain over MCP-based file manipulation — [n24q02m/better-godot-mcp](https://github.com/n24q02m/better-godot-mcp)
- [community] For AI-made assets, one project keeps a manifest per asset that records `ai_generated`, plus a licence table that must be maintained by hand — [orrery PR 90](https://github.com/seanGSISG/orrery/pull/90)

### Inferences
- Division of labour that follows from the sources. **Agent:** GDScript, data and value files, small text scenes built from few nodes, tests, command-line tools, Blender and provider scripts. **Human in the editor:** moving, renaming and duplicating files; import settings and bone maps; anything judged by eye or feel (animation blending, lighting, camera, combat timing).
- Connecting signals and building node trees in code (in `_ready`) rather than in the `.tscn` keeps logic where the agent can read and type-check it, and keeps scene files small enough to edit safely. This follows from the observation that scene-held wiring is the agent's weak spot; no source states it as a tested rule.
- Composition from small scenes (one enemy = one small scene plus a typed data resource) means a new enemy touches few files: a data entry, an imported model and a scene inheriting a shared base. That supports the four-hour target better than large hand-edited scenes.
- Hellbound-specific point: because asset files are not in git, their `.import` files, which hold import settings such as the retargeting configuration, are not automatically safe either. Whether the small text `.import` files and bone-map resources are versioned while the binaries stay out is a decision the developer should make; if not, the import settings must be reproducible from a script or a written recipe. That `.import` holds these settings is my understanding of Godot, not confirmed by the retargeting page.
- The cloud agent sees a project without assets. Scenes that reference missing models will log load errors there, so code and tests should run with primitive stand-ins (as the combat probe already does) and asset-dependent checks should run on the Windows PC only.
- After the agent creates a new script outside the editor, an `--import` run creates the `.uid` file and registers `class_name`; committing the `.uid` with the script keeps both machines consistent (the repo already contains `.uid` files).

### Gaps
- No source studied which project structures measurably improve agent success; all practices are experience-based.
- No current, Godot-4.7-proven library for safe programmatic `.tscn` editing was identified.
- How Godot handles `.import` files whose source asset is absent (cloud container) was not tested.
