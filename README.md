# Caelestia Dashboard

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
- `curl` for online lyrics, if you turn them on
- `nvidia-smi` only if you want GPU stats on an NVIDIA card

Everything else ships with Omarchy.

## Settings

Weather and online lyrics are **off** until you turn them on. Put the options you want in
`~/.config/omarchy/caelestia.json`. The dashboard reads the file again when you save it.

```json
{
  "weatherLocation": "Pune",
  "weatherAutoLocate": false,
  "onlineLyrics": false
}
```

| Option | Default | What it does |
|---|---|---|
| `weatherLocation` | `""` | A city name or `"lat,lon"`. Empty means no weather. |
| `weatherAutoLocate` | `false` | If `weatherLocation` is empty, find your location from your IP address. |
| `onlineLyrics` | `false` | Look up lyrics online when no local `.lrc` file matches. |

The Caelestia Lock plugin reads the same file, so one `weatherLocation` serves both.

## What goes over the network

The dashboard makes its own requests only after you set one of the options above. They all use
HTTPS, stop after 10 seconds, and are cut off past 512 KiB.

The one exception is cover art. The media player gives the dashboard an image address for the
playing track (for example a Spotify image, or a YouTube thumbnail for a video in your browser),
and the dashboard loads that image, as other media widgets do.

| When | Service | What it gets |
|---|---|---|
| `weatherLocation` is a city name | [Open-Meteo geocoding](https://open-meteo.com) | the city name |
| `weatherLocation` is `"lat,lon"` | [Nominatim](https://nominatim.openstreetmap.org) (OpenStreetMap) | those coordinates, to name the city |
| `weatherAutoLocate` is on | [ipwho.is](https://ipwho.is) | your IP address |
| any weather option is set | [Open-Meteo forecast](https://open-meteo.com) | the coordinates |
| `onlineLyrics` is on | [LRCLIB](https://lrclib.net) and [NetEase Cloud Music](https://music.163.com) | the playing track's title, artist, album and length |

Lyrics from `.lrc` files in `~/Music/Lyrics` always work and never leave your machine.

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
