#!/usr/bin/env bash
# Write a qmldir in every plugin folder that holds QML, listing each file (singletons
# marked). Quickshell's qs: loader and directory imports then see the same types.
set -eu
P="$(cd "$(dirname "$0")/.." && pwd)"
cd "$P"
for dir in $(find . -name '*.qml' -not -path './tests/*' -not -path './.superpowers/*' | xargs -n1 dirname | sort -u); do
  [ "$dir" = "." ] && continue
  : > "$dir/qmldir"
  for f in "$dir"/*.qml; do
    name=$(basename "$f" .qml)
    if grep -q '^pragma Singleton' "$f"; then echo "singleton $name 1.0 $name.qml"; else echo "$name 1.0 $name.qml"; fi >> "$dir/qmldir"
  done
done
