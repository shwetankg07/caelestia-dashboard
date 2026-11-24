# Caelestia dashboard port: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Caelestia's dashboard (all four tabs) as the Omarchy bar plugin `shwetankg07.dashboard`. It opens when you hover the clock in the middle of the bar.

**Architecture:** Copy Caelestia's QML (`modules/dashboard`, the components it uses, its QML services) into the plugin with the same folder tree. Rewrite each `qs.*` import as a relative directory import. Replace every import from Caelestia's C++ (`Caelestia`, `Caelestia.Config`, `Caelestia.Services`, `Caelestia.Multimedia`, `Caelestia.I18n`) with a QML singleton of the same name and the same properties, kept in `config/` and `services/`. Pure logic (parsers, the BPM estimate, font building, hover state) goes in `.js` files that the test harness checks.

**Tech Stack:** Quickshell 0.3.2 (Omarchy 4.5.0's shell), Qt 6 QML, `cava` 1.0.0, M3Shapes (`qt6-m3shapes-git`), fonts Material Symbols Rounded, Rubik and Google Sans Flex (bundled, OFL).

**Spec:** `docs/2026-11-24-dashboard-design.md`

**Source:** Caelestia shell at commit `1e44367` (2026-11-23), cloned to
`/tmp/claude-1000/-home-predator/9fa00ed2-edf2-4db7-8e48-8cd334843b50/scratchpad/src/caelestia` (`$CAE` below).
Plugin root `~/.config/omarchy/plugins/shwetankg07.dashboard` (`$P`).

## Global Constraints

- License GPL-3.0. Each copied file keeps its content. The README credits caelestia-dots/shell and names the source commit.
- Token values are Caelestia's defaults from `$CAE/plugin/src/Caelestia/Config/tokens.hpp` and `appearanceconfig.hpp`. Do not tune them.
- Config defaults are Caelestia's own: `dashboard.enabled/showOnHover/showDashboard/showMedia/showPerformance/showWeather = true`, `dashboard.mediaUpdateInterval = 500`, `dashboard.resourceUpdateInterval = 1000`, `general.mediaGifSpeedAdjustment = 300`, `paths.mediaGif = assets/bongocat.gif`, `paths.lyricsDir = ~/Music/lyrics/`.
- The cat GIF speed is `bpm / 300`, and the BPM starts at 120.
- Never run `nvidia-smi` unless `/sys/bus/pci/devices/<dgpu>/power/runtime_status` reads `active`.
- No poll timer and no `cava` process runs while the panel is closed.
- Colours come from `qs.Commons` `Color` (live theme), never hard-coded.
- No `hyprctl` dispatch or reload, no workspace changes, no screenshots of his desktop. Tests run off-screen: `QT_QPA_PLATFORM=offscreen qs -p tests/shell.qml`.
- Ask him before every `omarchy-restart-shell`, before editing `~/.config/omarchy/shell.json`, and before any push.
- Commits: local only, no Co-Authored-By line.

## Review Focus

1. No player running, or a player with no art or no length: Dash and Media show Caelestia's "No media" state, the cat stays still, and nothing throws. Test in Task 4.
2. The dGPU is suspended: the GPU card shows no reading and `nvidia-smi` never runs. When it is `active`, the card reads usage and temp. Test in Task 3.
3. Offline (no network): weather and lyrics show their empty states once, with no retry loop that spams the log. Test in Task 4.
4. The mouse crosses from the clock to the panel: the panel stays open. When the mouse leaves both, the panel closes, and `cava` and all poll timers stop. Test in Task 6.
5. Two monitors (eDP-2 and HDMI-A-1 each have a bar): the panel opens on the screen whose clock was hovered. Test in Task 6.

---

### Task 1: Plugin base, tokens, fonts, colours

**Files:**
- Create: `$P/manifest.json`, `$P/LICENSE` (copy of `$CAE/LICENSE`), `$P/README.md`, `$P/.gitignore`
- Create: `$P/config/qmldir`, `Tokens.qml`, `Config.qml`, `FontBuilder.js`, `Curves.js`
- Create: `$P/services/Colours.qml` (+ `services/qmldir`)
- Create: `$P/assets/` (`bongocat.gif`, `google-sans-flex/` with its LICENSE, copied from `$CAE/assets`)
- Test: `$P/tests/shell.qml`, `$P/tests/run.sh`, `$P/tests/FontTest.qml`

**Interfaces:**
- Produces: singleton `Tokens` with `rounding.*`, `spacing.*`, `padding.*` (values from tokens.hpp; `rounding.full` = 2147483647, `rounding.scale` = 1), `font.{headline,title,body,label,mono,icon}.{large,medium,small}` as `font` values, `font.icon.extraLarge`, `font.*.builders.{large,medium,small}` and `font.icon.builders.extraLarge` as FontBuilder objects, `font.clock` (FontBuilder, family Rubik), `font.icon.size(pt)`, `anim.<curve>` as `bezierCurve` arrays for QML `Easing.BezierSpline`, `anim.durations.*`, `sizes.dashboard.*`.
- Produces: `FontBuilder.js` `make(fontObj)` → object with chainable `family(s) size(pt) weight(w) italic(b) stretch(n) letterSpacing(v) capitalisation(c) vaxis(tag,v) vaxes(map) fill(v) grade(v) width(v) scale(f)` and `build()` → `Qt.font(...)` with `variableAxes`. `size()` also sets the `opsz` axis and `weight()` sets `wght`, the same as fontbuilder.cpp. The default axes are `{ROND: 25}`, except on mono.
- Produces: `Curves.js` `toBezier(points)` → the flat array QML's `easing.bezierCurve` takes. Caelestia's lists already use that layout (c1x c1y c2x c2y ex ey per segment), so the function only checks the length is a multiple of 6.
- Produces: singleton `Config` with the defaults listed under Global Constraints, plus `border.thickness = 1`, `dashboard.showClockSeconds = false`, `dashboard.performance.show{Cpu,Gpu,Memory,Storage,Network,Battery} = true`.
- Produces: singleton `Colours` with `palette` and `tPalette` holding every `m3*` role the ported files read, plus `light` (bool) and `layer(c, n)`. Each role is derived from `Commons.Color.background/foreground/accent/muted/urgent` with `Qt.tint`/`Qt.lighter`. Pin the mapping: `m3surface` = background, `m3onSurface` = foreground, `m3primary` = accent, `m3secondary` = accent at 70% toward foreground, `m3tertiary` = urgent mixed 50% with accent, `m3surfaceContainer*` = background lifted 4/6/8/11/14% toward foreground (Lowest..Highest), `m3outline` = muted, `m3onPrimary` = background. `light` = background luminance > 0.5.
- `manifest.json`: schemaVersion 1, id `shwetankg07.dashboard`, name "Dashboard", license "GPL-3.0-only", kinds `["bar-widget"]`, entryPoints `{barWidget: "BarWidget.qml"}`, barWidget `{displayName "Dashboard", category "Time", allowMultiple false, defaultSection "center", defaults {format "ddd d MMM HH:mm"}}`.

- [ ] **Step 1: Write `tests/run.sh` and `tests/shell.qml`.** The harness loads every `tests/*Test.qml`. Each test calls `T.check(name, cond)`, and the harness prints `PASS name` or `FAIL name`, then `DONE n failed`, and exits. `run.sh` exits non-zero on any FAIL or on a QML warning that names a `$P` file.
- [ ] **Step 2: Write `tests/FontTest.qml`.** Checks: `FontBuilder.make(Tokens.font.body.medium).size(20).build().pointSize === 20`; the same font's `variableAxes.opsz === 20`; `Tokens.font.title.small.weight === Font.Medium`; `Tokens.font.icon.large.pointSize === 24` (int(32/1.33)); `Tokens.sizes.dashboard.mediaTabWidth === 1000`; `Tokens.anim.expressiveDefaultSpatial.length === 6`; `Colours.palette.m3primary == Commons.Color.accent`.
- [ ] **Step 3: Run `tests/run.sh`.** Expect it to fail because Tokens is not defined.
- [ ] **Step 4: Implement the files above.** Load Google Sans Flex with a `FontLoader` in `Tokens.qml`. Its family name becomes the default family for headline, title, body and label.
- [ ] **Step 5: Run `tests/run.sh`.** Expect `DONE 0 failed`.
- [ ] **Step 6: Run `omarchy plugin validate $P`.** Expect it to pass.
- [ ] **Step 7: Commit** `feat: plugin base with Caelestia tokens, fonts and theme colours`.

### Task 2: Shared components

**Files:**
- Copy from `$CAE/components`, keeping the same paths: `Anim, CAnim, AnchorAnim, AnimLoader, ClipRect, Logo, MaterialIcon, ScreenState, StateLayer, StyledRect, StyledText`, `containers/StyledListView, StyledFlickable`, `controls/ButtonBase, CircularProgress, CircularIndicator, CustomMouseArea, IconButton, LoadingIndicator, Menu, MenuItem, SplitButton, StyledProgressBar, StyledSlider, StyledScrollBar`, `effects/ColouredIcon, Colouriser, Elevation, Mask`, `images/FadeImage`, `widgets/CoverArt, WavyTopRect`, all of `filedialog/`. Add a `qmldir` per folder.
- Create: `$P/tests/ComponentsTest.qml`

**Interfaces:**
- Consumes: `Tokens`, `Config`, `Colours` (Task 1).
- Produces: the same component names and properties as Caelestia's.
- Rewrite rules:
  - `import qs.X.Y` becomes the relative path to `$P/X/Y`.
  - `import Caelestia.Config` becomes the relative path to `config`.
  - `Tr.tr(s)` and `Tr.trCtx(s, ctx)` become `s`.
  - `Tr.trN(s, n)` becomes `s.arg(n)`.
  - `Tr.formatDateTime(d, f)` becomes `Qt.formatDateTime(d, f)`.
  - `Tr.locale` becomes `Qt.locale()`.
  - `CUtils.clamp` becomes `Math.min/max`.
  - Replace `CUtils.copyFile`, `toLocalFile` and `enumToString` with functions in `utils/CUtils.js`. `copyFile` runs `cp` through a `Process`.
  - `Anim.qml` maps its `type` enum to `Tokens.anim.<curve>` and `Tokens.anim.durations.<name>`, the way Caelestia's `Anim.qml` does.
- Leave out: `CustomShortcut` (no global shortcuts), the wallpaper and `Hypr` dependencies (only reachable from the launcher), and anything `Caelestia.Blobs` or `Caelestia.Components` draw. If a dashboard file needs one of these, port only the parts that file uses.

- [ ] **Step 1: Write `ComponentsTest.qml`.** It creates one of each component with `Qt.createComponent`, and checks `status === Component.Ready`, with `errorString()` in the failure message.
- [ ] **Step 2: Run it.** Expect it to fail.
- [ ] **Step 3: Copy and rewrite the files.** Do it with one `sed` script, `tools/port-imports.sh`, that the later tasks reuse, then fix by hand whatever is left.
- [ ] **Step 4: Run the tests.** Expect `DONE 0 failed` and no QML warnings.
- [ ] **Step 5: Commit** `feat: port Caelestia's shared components`.

### Task 3: System services (CPU, GPU, memory, storage, network, sysinfo)

**Files:**
- Create: `$P/services/Cpu.qml, Gpu.qml, GpuType.qml, Memory.qml, Storage.qml, NetworkUsage.qml, ServiceRef.qml`, `$P/utils/SysInfo.qml` (port of `$CAE/utils/SysInfo.qml`), `$P/utils/sysparse.js`
- Test: `$P/tests/SysTest.qml`, fixtures in `$P/tests/fixtures/`

**Interfaces:**
- Produces: `sysparse.js`:
  - `cpuTimes(procStat)` → `{idle, total}`, and `cpuPercent(prev, cur)` → 0..1
  - `memInfo(text)` → `{used, total, percentage}` in KiB, where used = MemTotal − MemAvailable
  - `netBytes(procNetDev)` → `{rx, tx}` summed over every interface except `lo`
  - `pickCpuTempHwmon(entries)` picks the hwmon named `coretemp`, then `k10temp`, then `acer`; `entries` is `[{name, path}]`
  - `gpuMayRead(runtimeStatus)` → true only for `"active"`
- Produces: singletons with Caelestia's property names.
  - `Cpu`: `name, percentage, temperature`
  - `Gpu`: `type, name, percentage, temperature, detecting`, and `GpuType.None/Nvidia/Generic`
  - `Memory`: `used, total, percentage`
  - `Storage`: `disks, primaryDisk, manualPrimaryDisk, percentage`
  - `NetworkUsage`: `downloadSpeed, uploadSpeed, downloadTotal, uploadTotal, downloadBuffer, uploadBuffer, historyLength = 30`
  - `SysInfo`: `osLogo, isDefaultLogo, wm, uptimeShort`
- `ServiceRef { service: X }` adds 1 to `X.refCount` while it exists. Each service's `Timer.running` is `refCount > 0`. The interval is `Config.dashboard.resourceUpdateInterval`.
- `Gpu`: find the NVIDIA device under `/sys/bus/pci/devices/*/vendor` (0x10de, class 0x03*). Each tick, read `power/runtime_status` first. Only when `gpuMayRead` is true, run `nvidia-smi --query-gpu=utilization.gpu,temperature.gpu,name --format=csv,noheader,nounits`. Otherwise leave `percentage` at 0 and `temperature` at -1.
- `Storage`: run `df -B1 --output=source,size,used,target -x tmpfs -x devtmpfs -x efivarfs` on each tick. Group by device, the way storage.cpp does.

- [ ] **Step 1: Save fixtures.** Use real copies of `/proc/stat` (two samples), `/proc/meminfo` and `/proc/net/dev`.
- [ ] **Step 2: Write `SysTest.qml`.** Pin these values: the parsed numbers match what the fixtures give by hand; `gpuMayRead("suspended") === false`; `gpuMayRead("active") === true`; with `refCount` 0, every service timer has `running === false`.
- [ ] **Step 3: Run it.** Expect it to fail.
- [ ] **Step 4: Implement.**
- [ ] **Step 5: Run the tests.** Expect `DONE 0 failed`. Also print one live reading of each service off-screen, and check that the GPU reads "no reading" while `runtime_status` is `suspended`.
- [ ] **Step 6: Commit** `feat: system services for the dashboard`.

### Task 4: Media, weather, lyrics, time

**Files:**
- Copy and port: `$CAE/services/Players.qml, Audio.qml, Time.qml, Weather.qml`, `$CAE/utils/Paths.qml, Images.qml, Strings.qml, Icons.qml`
- Create: `$P/services/Lyrics.qml`, `$P/services/Cava.qml`, `$P/utils/beat.js`, `$P/utils/lrc.js`, `$P/config/cava.conf`
- Test: `$P/tests/MediaTest.qml`

**Interfaces:**
- Produces: `beat.js`:
  - `onsets(frames, opts)`: a frame is an array of bar heights 0..1. An onset is a frame whose bass energy (mean of the lowest 3 bars) is above 1.5× its moving average over the last 43 frames (about 1 s at 43 fps), at least 0.25 s after the last onset.
  - `bpm(onsetTimes)`: the median interval of the last 8 onsets, as 60/interval, folded into 70–180 by doubling or halving. Returns `null` with fewer than 4 onsets.
- Produces: `Cava` runs `cava -p $P/config/cava.conf` (raw ascii output, `bars = 24`, `framerate = 43`, `bit_format = 8bit`, ascii delimiters) while `refCount > 0`. It exposes `values` (24 numbers, 0..1) and `bpm` (starts at 120, holds the last good value).
- Produces: `Audio.cava` → `Cava`, and `Audio.beatTracker` → an object with `bpm`. Port only the parts of `Audio.qml` the dashboard reads.
- Produces: `Lyrics` with the properties and functions the media tab uses: `lyrics, loading, hasLyrics, offset, selectedCandidate, setTrack(), clearTrack(), indexForTime(t), timeForIndex(i)`. Search order and endpoints are copied from `lyrics.cpp`: local `~/Music/lyrics/`, then lrclib `api/get`, then `api/search`, then NetEase. `lrc.js` has `parse(text)` → `[{time, text}]`, sorted.
- `Weather`: port as-is. Use the same open-meteo and ip-api calls and the same 1-retry behaviour. Do not add any retry loop.

- [ ] **Step 1: Write `MediaTest.qml`.** It checks:
  - a synthetic 120 BPM kick train (a bass spike every 0.5 s at 43 fps, 10 s long) → `bpm` within 115–125
  - a 60 BPM train folds to 120
  - silence → `bpm(...) === null`
  - `lrc.parse("[00:12.34]a\n[00:05.00]b")` returns `[{time: 5, text: "b"}, {time: 12.34, text: "a"}]`
  - `Players.active === null` gives `Players.list.length === 0` with no throw
- [ ] **Step 2: Run it.** Expect it to fail.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests.** Expect `DONE 0 failed`. Live check, off-screen: with music playing, `Cava.bpm` changes from 120 within 10 s. Use `Weather.reload()` once to check the parse, and check the city name.
- [ ] **Step 5: Commit** `feat: media, beat, weather and lyrics services`.

### Task 5: Dashboard tabs

**Files:**
- Copy and port all of `$CAE/modules/dashboard/` (Content, Dash, Media, Performance, Tabs, WeatherTab, Wrapper, `dash/*`, `media/*`, `performance/*`)
- Test: `$P/tests/render.qml` (off-screen render to PNG), `$P/tests/TabsTest.qml`

**Interfaces:**
- Consumes: everything from Tasks 1–4.
- Produces: `modules/dashboard/Content.qml` with Caelestia's `screenState` and `facePicker` contract. `ScreenState` holds `dashboard` (bool) and `dashboardTab` (int).
- `User.qml` keeps M3Shapes when `import M3Shapes` resolves. `$P` does not ship a fallback until it turns out the package is missing.

- [ ] **Step 1: Write `TabsTest.qml`.** For each of the four tabs, create `Content` with `screenState.dashboardTab = i` and check it loads with no warnings. Add one check: `implicitWidth > 0`.
- [ ] **Step 2: Run it.** Expect it to fail.
- [ ] **Step 3: Port the files** with `tools/port-imports.sh`.
- [ ] **Step 4: Run the tests.** Expect `DONE 0 failed`.
- [ ] **Step 5: Render each tab** with `tests/render.qml` to `tests/out/tab-<n>.png`. Look at each one, then compare it side by side with Caelestia's screenshots in its README.
- [ ] **Step 6: Commit** `feat: port Caelestia's dashboard tabs`.

### Task 6: Bar widget, panel window, hover, IPC

**Files:**
- Create: `$P/BarWidget.qml`, `$P/DashboardWindow.qml`, `$P/hover.js`
- Test: `$P/tests/HoverTest.qml`

**Interfaces:**
- Produces: `hover.js` `next(state, event)`, a pure state machine.
  - States: `closed`, `open`, `closing`.
  - Events: `enterClock`, `leaveClock`, `enterPanel`, `leavePanel`, `timeout`, `toggle`.
  - `closing` arms a 150 ms grace timer. Entering the clock or the panel during that time cancels it.
- `BarWidget.qml`: a `BarWidget` (`qs.Ui`) with moduleName `shwetankg07.dashboard`. It shows the clock text with `WidgetButton`, using `setting("format", "ddd d MMM HH:mm")` and `SystemClock` at minute precision. It has a `HoverHandler` that feeds `hover.js`. `ShellIpc` target `shwetankg07.dashboard` provides `toggle()`, `open()`, `close()`, and `status()` returning `"open"` or `"closed"`.
- `DashboardWindow.qml`: a `PanelWindow` on `bar` screen.
  - Anchors: top, left, right. `exclusionMode` Ignore. Layer `Top`. Namespace `shwetankg07-dashboard`. `keyboardFocus` None.
  - `margins.top` = `bar.barSizeFor(screen.name)`.
  - The mask covers only the drawn panel.
  - The background is one `Shape` path: the card plus two concave corners of radius `Tokens.rounding.extraLarge` that meet the bar's bottom edge. Fill = `Commons.Color.bar.background`.
  - The content is `modules/dashboard/Wrapper.qml`. Its `offsetScale` slide and fade stay as Caelestia wrote them.
- Placement in `~/.config/omarchy/shell.json`: replace the `omarchy.clock` entry in `bar.layout.center` with `{"id": "shwetankg07.dashboard", "format": "ddd d MMM HH:mm"}`, then run `omarchy plugin disable omarchy.clock`. **Ask him first.**

- [ ] **Step 1: Write `HoverTest.qml`.** It checks:
  - enterClock → `open`
  - leaveClock → `closing`; enterPanel before the timeout → `open`
  - leavePanel → `closing`; timeout → `closed`
  - toggle from `closed` → `open`, and toggle from `open` → `closed`
  - 5 events in random order never leave an invalid state
- [ ] **Step 2: Run it.** Expect it to fail.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests.** Expect `DONE 0 failed`. Render `DashboardWindow` off-screen, then look at the PNG: the corners join the bar edge, and the panel is centred.
- [ ] **Step 5: Validate.** `omarchy plugin validate $P` passes.
- [ ] **Step 6: Ask him** to OK the shell.json edit and `omarchy-restart-shell`. Then enable the plugin and check the log at `/run/user/1000/quickshell/` for warnings from `$P`.
- [ ] **Step 7: He hovers the clock and looks.** Check `omarchy-shell shwetankg07.dashboard status` while it is open and after it closes. Check with `pgrep -a cava` that only omaudix's cava is left after close. On a second monitor, check that it opens on the hovered screen.
- [ ] **Step 8: Commit** `feat: dashboard bar widget and panel`.

### Task 7: Cost check and README

- [ ] **Step 1: Measure.** Use the same method as on 11-08 (the iGPU busy % from the i915/xe engine counters and CPU % of `quickshell`), three times: panel closed, open on Dash, and open on Media with music. Write the numbers in the README.
- [ ] **Step 2: Write the README.** Cover what it is, credit to Caelestia (GPL-3.0, commit `1e44367`), install (the three packages), placement, and the IPC call.
- [ ] **Step 3: Commit** `docs: README with costs and credit`.
