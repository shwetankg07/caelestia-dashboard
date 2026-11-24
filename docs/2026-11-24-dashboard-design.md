# Caelestia dashboard for Omarchy: design

Date: 2026-11-24. Status: draft, waiting for his approval.

## Intent

He wants Omarchy to feel like Caelestia. The first thing he pictures is
Caelestia's dashboard: you move the mouse to the middle of the bar, a panel
drops down, a cat dances in time with the music, and you can see CPU and temps.
His instruction: **copy what Caelestia does, nothing else.**

## Goals

- A faithful port of Caelestia's dashboard (`caelestia-dots/shell`,
  `modules/dashboard/`) as one Omarchy shell plugin.
- All four tabs, in Caelestia's order and layout:
  1. **Dash**: weather, user card (`~/.face`, OS logo, WM, uptime), date/time,
     calendar, CPU/RAM/disk rings, mini media card with the bongo cat.
  2. **Media**: cover art with the audio visualiser around it, track details,
     controls, lyrics.
  3. **Performance**: CPU and GPU cards (usage + temp), memory, storage,
     network, battery.
  4. **Weather**: the full weather tab.
- Same behaviour as Caelestia: opens on hover (`showOnHover: true`), closes
  when the mouse leaves, slides down and fades in with Caelestia's animation
  curves, and has an IPC `toggle`.
- The cat GIF plays only while music plays. Its speed = BPM / 300, the same as
  Caelestia's `mediaGifSpeedAdjustment`, and the BPM starts at 120.
- Services tick only while the panel is open, like Caelestia's `ServiceRef`.
  Closed, the plugin costs nothing.

## Non-goals

- The rest of Caelestia: the screen border frame, launcher, sidebar,
  notifications, OSD, session menu, lock screen, and wallpaper-based Material
  You colours. Each one can be a later plugin.
- No keybind, no settings UI, no translations (English strings only).
- Nothing that Caelestia's dashboard does not do.

## Anti-goals (a failure even if it works)

- Waking the NVIDIA dGPU. On this laptop it is normally runtime-suspended.
- Any CPU or iGPU cost while the panel is closed. He chose smooth over blur.
- Breaking or reshaping Omarchy's bar beyond the clock slot.
- Touching his Hyprland session to test (no workspace dispatches, no
  `hyprctl reload`, no headless monitors).

## Constraints

- **Omarchy 4.5.0, quickshell 0.3.2 (git r7).** A plugin lives in
  `~/.config/omarchy/plugins/<id>/` as a real directory (the validator refuses
  symlinks), with a `manifest.json` (schemaVersion 1). `kinds` include
  `bar-widget`, `service`, `panel`, `overlay`, `menu`, `bar`. Check with
  `omarchy plugin validate <dir>`. Bar widget API: `bar.foreground/background`,
  `bar.position`, `bar.barSize`, `bar.run`, `bar.requestPopout/releasePopout`
  (see `/usr/share/omarchy/shell/plugins/bar/README.md`).
- **QML edits only show after `omarchy-restart-shell`.** This restarts his bar,
  so ask him before every restart.
- **License: GPL-3.0.** The port copies Caelestia's QML, so the plugin is
  GPL-3.0, keeps Caelestia's copyright notices, and credits Caelestia in the
  README.
- **Caelestia's compiled C++ module cannot be used.** Each part the dashboard
  imports from `Caelestia`, `Caelestia.Config`, `Caelestia.Services`,
  `Caelestia.Multimedia`, `Caelestia.I18n` gets a small QML/JS stand-in (see
  the table below).
- **Missing fonts:** Material Symbols Rounded (all icons are ligatures in this
  font), Rubik, and Google Sans Flex are not installed.
- **No push, no GitHub repo, no package install** without his explicit yes for
  that exact action.

## Approaches

| | Approach | Trade-off |
|---|---|---|
| **A (picked)** | Port Caelestia's dashboard QML and replace its C++ parts with QML/JS stand-ins | Closest copy for the least work. Must be GPL-3.0. |
| B | Rewrite from zero to look the same | Any license, but more work, and details drift from the original. Goes against "just copy". |
| C | Run the real Caelestia shell next to Omarchy's, with only the dashboard on | Most exact, but two shells fight over notifications and the tray. Needs a C++ build and about 25 packages, and opens from Caelestia's frame, not his bar. |

He picked **A** on 2026-11-24.

## Design

### Shape

One plugin, id `shwetankg07.dashboard`, name "Dashboard", kind `bar-widget`
(plus `service` only if a separate always-loaded part turns out to be needed).

- **Trigger:** the widget takes the place of `omarchy.clock` in the bar's
  `center` slot. It shows the same clock text, using the same `format` setting
  the clock has now (`ddd d MMM HH:mm`). Hovering it opens the dashboard.
  Omarchy's own clock popup goes away, and the Dash tab's calendar replaces it.
- **Panel:** centred under the bar. Its background matches the bar background
  and joins the bar's bottom edge with concave (inverted) corners, the way
  Caelestia's drawer joins its border. It stays open while the mouse is over
  the clock or the panel, and closes when the mouse leaves both.
- **IPC:** `omarchy-shell shwetankg07.dashboard toggle`.

### Port map: Caelestia part → stand-in

| Caelestia | Stand-in |
|---|---|
| `Players` (QML service) | port as-is on `Quickshell.Services.Mpris` |
| `Weather` (QML service, open-meteo + ip-api geolocation) | port as-is |
| `Audio.beatTracker` (C++, aubio tempo) | BPM estimated from `cava` raw output: bass-band onsets, median inter-onset interval, clamped, starts at 120 |
| `Caelestia.Multimedia` visualiser (C++, cava) | the same `cava` process feeds the bars around the cover |
| `Cpu` (C++: `/proc/stat`, lm_sensors package temp) | `/proc/stat` + coretemp `Package id 0` hwmon in `/sys` |
| `Gpu` (C++: `nvidia-smi` / drm sysfs) | read `/sys/bus/pci/devices/<dgpu>/power/runtime_status` first. Only when it is `active`, read usage/temp (nvidia-smi or hwmon). When suspended, show the card with no reading. **Never wake the dGPU.** |
| `Memory`, `Storage`, `NetworkUsage` (C++) | `/proc/meminfo`, `df`/statvfs of `/`, `/proc/net/dev` |
| `Lyrics` (C++, lrclib + NetEase, local `~/Music/lyrics/`) | port to QML `XMLHttpRequest` with the same backends and the same default |
| `SysInfo` (OS logo, WM, uptime) | `/etc/os-release`, `$XDG_CURRENT_DESKTOP`, `/proc/uptime` |
| `ServiceRef` / `TickingService` | a ref count that starts and stops each poll timer and the cava process |
| `Caelestia.Config` / `Tokens` (sizes, rounding, spacing, fonts, animation curves) | one `Tokens.qml` singleton with Caelestia's default values copied in |
| `Colours` (Material 3 palette from wallpaper) | M3 role names (`m3surfaceContainer`, `m3primary`, `m3secondary`, `m3tertiary`, `m3onSurface`, ...) mapped onto Omarchy's `qs.Commons Color` singleton, so the panel follows the current theme live |
| `Caelestia.I18n` `Tr.tr()` | plain strings |
| `M3Shapes` (C++, `qt6-m3shapes-git`) | install the AUR package if he says yes. If not, use QML `Shape` paths that look the same. |
| `qs.components` (`StyledText`, `StyledRect`, `MaterialIcon`, `IconButton`, `CircularProgress`, `Anim`, `CAnim`, `StateLayer`, `SplitButton`, `TabButton`, `StyledSlider`, ...) | copy only the components the dashboard uses, trimmed of their C++ imports |
| `filedialog` (pick `~/.face`) | port, or call a portal/zenity file picker |
| assets `bongocat.gif` | copy from Caelestia's `assets/` |

### Fonts

Install `ttf-material-symbols-variable` and `ttf-rubik-vf` (needs his yes).
Google Sans Flex: Caelestia ships it in `assets/google-sans-flex/`. Check its
license before copying it in. If it is not free to copy, install a package or
fall back to Rubik.

### Checks

- Pure logic goes in `.js` files with one small runnable test file (BPM
  estimator, `/proc/stat` delta, meminfo/net parsers, runtime_status gate),
  with fake inputs like Turbine's `tests/fan_test.sh`. It never touches real
  hardware.
- `omarchy plugin validate`, plus a load check in the log after he OKs
  `omarchy-restart-shell`.
- He opens the panel and looks; I never drive his desktop for screenshots.
- Measure the iGPU and CPU cost with the panel closed and open, the same way
  as the 11-08 measurements.

## Left to the builder

The file layout inside the plugin, the exact M3 → Omarchy colour mapping,
the onset threshold and window for the BPM estimate, the cava config (bars,
framerate), and whether the panel is a `PopupWindow` or its own `PanelWindow`.
The order of work: Dash tab first (it holds the cat and the rings he
remembers), then Performance, Media (visualiser, then lyrics), and Weather.

## Calls I made (his to check)

1. The widget replaces `omarchy.clock` in the bar centre. Omarchy's clock popup
   goes away.
2. The GPU card never wakes the dGPU. This is the one place where the port
   changes Caelestia's behaviour.
3. Code lives in `~/.config/omarchy/plugins/shwetankg07.dashboard`, in a local
   git repo only, the same setup as Turbine. Nothing goes to GitHub until he
   says so.
4. The BPM comes from cava, not aubio, so it is an estimate.
5. English only.
