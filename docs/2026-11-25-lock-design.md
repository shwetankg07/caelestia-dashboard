# Caelestia lock screen on Omarchy: design

## Intent

He wants Omarchy to feel like Caelestia. The dashboard port is live and he likes it. The next
piece is Caelestia's lock screen ("like the lock screen", "thats cool"). The rule from the
dashboard still holds: copy what Caelestia does, nothing else.

## Goals

The lock screen looks and moves like Caelestia's (caelestia-dots/shell 1e44367, `modules/lock`):

- Background: a blurred screencopy of the screen as it was (Caelestia default, `useWallpaper: false`).
- Lock-in motion: a lock icon spins in, then the card grows to 0.7 × screen height at 16:9
  (`Tokens.sizes.lock`), and the content scales in.
- Card layout, three columns:
  - left: weather, system info (Fetch), media with cover art
  - centre: clock, date, profile picture, password field, state messages
  - right: CPU/GPU/memory/storage gauges (Resources), notifications (NotifDock)
- Unlock motion: the content shrinks back into the lock icon and fades, then the session unlocks.

## Non-goals

- Face unlock (howdy) and Caelestia's session buttons. Caelestia ships the buttons off; howdy is not installed.
- Caelestia's own lock shortcuts and `lock` IPC. Omarchy's stay.
- Actions on notifications from the lock screen.

## Anti-goals (a failure even if it looks right)

- The session does not lock, or locks late before suspend.
- Keys do not reach the password field (after a VT switch, a DPMS wake, or a monitor change).
- Another plugin can read what he types.
- A broken screen leaves him with no way back in.
- The NVIDIA dGPU wakes because of the lock screen.

## Approaches

1. A separate lock program, started by rewired lock triggers. It gives isolation, but the lock
   shows 0.5–1 s late, every trigger must be rewired, and it needs its own crash recovery.
2. An in-shell plugin service. The lock is instant, but the password field sits in the same
   object graph as every third-party plugin, and Omarchy's restart-while-locked recovery does
   not know about it.
3. **Chosen:** `omarchy plugin clone omarchy.lock`, then replace only the screen. Omarchy gives
   the clone the built-in lock's `authentication` capability (PluginRegistry
   `stampHostCapabilities`). So the clone keeps the isolated slot, every trigger (Super+Ctrl+L,
   idle, lid, sleep-lock "secure" wait), and the stranded-lock recovery. He picked 3 after he
   learned about clone; he had first picked 1.

## Constraints

- **Boundary.** The clone is `~/.config/omarchy/plugins/predator.lock` (clone names it `$USER.lock`).
  `Service.qml` stays Omarchy's code, except for the one unlock hook below. The screen is
  swapped behind the `LockView` contract:
  - props: `backgroundPath`, `videoPosterPath`, `backgroundVersion`, `fingerprintConfigured`,
    `fingerprintUnavailable`, `authenticatingPassword`, `failureMessage`, `failedAttempts`,
    `inputEnabled`, `loadBackground`, `passwordText`
  - signals: `submitPassword(password)`, `passwordTextEdited(password)`,
    `clearFailureRequested()`, `wakeRequested()`
- **Keep Omarchy's input safety**, all of it:
  - drop key auto-repeat except Backspace and Delete
  - give focus back to the field when the active focus item changes
  - Escape and Ctrl+U clear the field
  - every key and mouse move sends `wakeRequested`
  - the field is read-only while a password is checked
  - placeholder text for "checking" and for the failure message
  - fingerprint icon and "unavailable" notice when a reader is configured
- **Pam adapter.** Caelestia's centre widgets read `lock.pam.*`. A small adapter maps the
  `LockView` contract onto that shape:
  - `buffer` ← `passwordText`
  - `passwd.active` ← `authenticatingPassword`
  - `fprint.available` ← `fingerprintConfigured`
  - `face.available` ← false
  - `state` comes from `failureMessage` and `failedAttempts`
  - writes to `buffer` become `passwordTextEdited`, and submit becomes `submitPassword`

  Omarchy's `Service` stays the only code that talks to PAM (`omarchy-lock-password`).
- **Fallback.** The Caelestia screen loads through a Loader. If it fails to load, the clone
  shows Omarchy's original screen, which is kept in the clone as `OmarchyLockView.qml`. A
  broken port must give the old lock, never no lock.
- **Unlock hook.** Today `finishUnlock()` drops the lock at once, and that destroys the surface,
  so no unlock motion can play. The hook: on success the Service asks the screen to play its
  unlock motion, then unlocks when the screen reports done. A 1000 ms timer unlocks anyway. A
  hung animation must never keep him locked out.
- **Self-contained.** The Caelestia parts the lock needs (tokens, fonts, colours, components,
  Players, Weather, Cpu, Gpu, Memory, Storage, SysInfo, Time) are copied into the clone from
  the dashboard port, not imported from it. A dashboard edit, disable or removal must never
  touch the lock. (Builder's call, see below.)
- **dGPU.** The GPU gauge uses the dashboard's `runtime_status` gate. A suspended dGPU is
  never read.
- **Background capture.** The compositor refuses screen capture once the session is locked.
  Caelestia warms up screencopy ahead of time for that reason; the clone does the same (the
  service is keepLoaded). If the capture is still empty, the background falls back to Omarchy's
  wallpaper (`backgroundPath`), blurred the same way.
- **Notifications** are read-only from `~/.local/state/omarchy/notifications/live.json`
  (FileView, watchChanges), mapped to the fields Caelestia's NotifGroup reads (app, summary,
  body, image, time).

## Testing

- Off-screen, one Quickshell per test (as in the dashboard):
  - adapter mapping
  - input safety (auto-repeat dropped, Escape and Ctrl+U clear, submit emits once and clears)
  - the fallback (a broken view gives Omarchy's view)
  - notification JSON mapping
  - the unlock hook (done → unlock, no done → unlock at 1000 ms)
  - every view part loads
- Live, step 1: `omarchy-shell lock preview` shows the screen without locking.
- Live, step 2: a real lock, with him at the keyboard and the rescue path ready.
  - Rescue: Ctrl+Alt+F3, log in, run `omarchy plugin disable predator.lock`. The built-in
    lock returns and its stranded-lock check takes over the held lock. He then types his
    password on Omarchy's screen.
  - Check after the test: the dGPU `runtime_active_time` did not change.
- Rollback: `omarchy plugin disable predator.lock`. The built-in lock comes back.

## Left to the builder

- The port map from Caelestia files to the clone, and the stand-ins for Caelestia C++ parts
  (reuse the dashboard's).
- Whether edits to the keepLoaded service need `omarchy-restart-shell` to show in preview. Ask
  him before any restart.
- Builder's calls, made here:
  - copy, not share, the Caelestia parts
  - screencopy background (Caelestia default; it shows a heavily blurred picture of what was
    on screen)
  - unlock waits for the animation, at most 1 s
  - fall back to Omarchy's screen if the port fails to load
  - record the source Omarchy version in the clone's README
