# Dashboard (Caelestia port)

Caelestia's dashboard for the Omarchy bar. It is a clock for the middle of the bar;
hover it and the dashboard drops down from the bar with weather, calendar, system rings,
the bongo cat, a media tab with visualiser and lyrics, and performance and weather tabs.

## Install

```bash
omarchy plugin add https://github.com/shwetankg07/caelestia-dashboard --enable
```

Pick the middle of the bar when it asks. Then take Omarchy's own clock off the bar:

```bash
omarchy plugin disable omarchy.clock
```

### Dependencies

- `cava` for the media visualiser (in the Arch `extra` repo)
- `curl` for weather (from [Open-Meteo](https://open-meteo.com), no key needed)
- `nvidia-smi` only if you want GPU stats on an NVIDIA card

Everything else ships with Omarchy.

## Remove

```bash
omarchy plugin remove shwetankg07.dashboard
omarchy plugin enable omarchy.clock
```

## Credits and license

This is a port of the dashboard from [caelestia-dots/shell](https://github.com/caelestia-dots/shell)
(commit `1e44367`, 2026-11-23). Its QML is Caelestia's, with Caelestia's compiled C++ parts
replaced by QML stand-ins. Licensed GPL-3.0, like Caelestia. Google Sans Flex is under the
SIL Open Font License (`assets/google-sans-flex/LICENSE`).
