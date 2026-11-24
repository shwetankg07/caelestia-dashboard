#!/usr/bin/env bash
# Copy Caelestia QML files into the plugin at the same relative path, rewriting imports:
#   qs.a.b                     -> "<up>a/b"
#   Caelestia, .Config, .I18n  -> "<up>config"        (Tokens, Config, Tr, CUtils stand-ins)
#   Caelestia.Services/.Multimedia -> "<up>services"
#   Caelestia.Components/.Blobs/.Images/.Models -> "<up>components/native" (QML stand-ins for C++ items)
# Usage: tools/port.sh CAELESTIA_ROOT path/in/caelestia.qml ...
set -eu
P="$(cd "$(dirname "$0")/.." && pwd)"
CAE="$1"; shift
for rel in "$@"; do
  src="$CAE/$rel"; dst="$P/$rel"
  mkdir -p "$(dirname "$dst")"
  depth=$(tr -cd / <<<"$rel" | wc -c)
  up=""; for ((i = 0; i < depth; i++)); do up="../$up"; done
  UP="$up" perl -pe '
    s{^import qs\.([\w.]+)\s*$}{ (my $p = $1) =~ s#\.#/#g; "import \"$ENV{UP}$p\"\n" }e;
    s{^import Caelestia(\.Config|\.I18n)?\s*$}{import "$ENV{UP}config"\n};
    s{^import Caelestia\.(Services|Multimedia)\s*$}{import "$ENV{UP}services"\n};
    s{^import Caelestia\.(Components|Blobs|Images|Models)\s*$}{import "$ENV{UP}components/native"\n};
  ' "$src" | awk '!(/^import / && seen[$0]++)' > "$dst"
done
