#!/usr/bin/env bash
# Runs the QML tests off-screen in a throwaway Quickshell root, so nothing touches the
# running Omarchy shell or the desktop. Usage: tests/run.sh [TestName ...]
set -u
P="$(cd "$(dirname "$0")/.." && pwd)"
ROOT="${XDG_RUNTIME_DIR:-/tmp}/shwetankg07-dashboard-tests"
rm -rf "$ROOT" && mkdir -p "$ROOT/out"
for d in Commons Ui services; do ln -s "/usr/share/omarchy/shell/$d" "$ROOT/$d"; done
ln -s "$P" "$ROOT/p"
cp "$P/tests/shell.qml" "$ROOT/shell.qml"
names="${*:-$(cd "$P/tests" && ls ./*Test.qml | sed 's|^\./||; s/\.qml$//' | tr '\n' ' ')}"
# One Quickshell per test, so one test's open dashboard cannot hold another's services.
# Images go to $ROOT/out, outside the plugin: any file change in the plugin folder makes the live shell
# reload the plugin. Offscreen Qt Quick uses the software scene graph: shader effects (MultiEffect, so every
# ClipRect) draw nothing in tests/out PNGs. Shapes, text and layout are still real.
fail=0
for n in $names; do
  out="$ROOT/$n.log"
  DASH_TESTS="$n" DASH_OUT="$ROOT/out" QT_QPA_PLATFORM=offscreen timeout 120 qs -p "$ROOT/shell.qml" >"$out" 2>&1
  grep -E '(PASS|FAIL|DONE|INFO) ' "$out" | sed -E 's/^.*qml[^:]*: //; s/^DONE/DONE '"$n"':/'
  # A missing ~/.face is normal: Caelestia shows its fallback icon, Qt still logs the miss.
  warn=$(grep -E "qs:@/qs/p/|@p/|$ROOT/p/|$P/" "$out" | grep -vE '(PASS|FAIL|DONE|INFO) |Cannot open: file://.*/\.face$')
  [ -n "$warn" ] && { echo "QML WARNINGS ($n):"; echo "$warn"; }
  grep -q 'DONE 0 failed' "$out" && [ -z "$warn" ] || fail=1
done
exit $fail
