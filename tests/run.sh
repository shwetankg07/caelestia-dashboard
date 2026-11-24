#!/usr/bin/env bash
# Runs the QML tests off-screen in a throwaway Quickshell root, so nothing touches the
# running Omarchy shell or the desktop. Usage: tests/run.sh [TestName ...]
set -u
P="$(cd "$(dirname "$0")/.." && pwd)"
ROOT="${XDG_RUNTIME_DIR:-/tmp}/shwetankg07-dashboard-tests"
rm -rf "$ROOT" && mkdir -p "$ROOT"
for d in Commons Ui services; do ln -s "/usr/share/omarchy/shell/$d" "$ROOT/$d"; done
ln -s "$P" "$ROOT/p"
cp "$P/tests/shell.qml" "$ROOT/shell.qml"
names="${*:-$(cd "$P/tests" && ls ./*Test.qml | sed 's|^\./||; s/\.qml$//' | tr '\n' ' ')}"
out="$ROOT/out.log"
DASH_TESTS="$names" DASH_OUT="$P/tests/out" QT_QPA_PLATFORM=offscreen timeout 120 qs -p "$ROOT/shell.qml" >"$out" 2>&1
grep -E '(PASS|FAIL|DONE|INFO) ' "$out" | sed -E 's/^.*qml[^:]*: //'
warn=$(grep -E "qs:@/qs/p/|@p/|$ROOT/p/|$P/" "$out" | grep -vE '(PASS|FAIL|DONE|INFO) ')
[ -n "$warn" ] && { echo "QML WARNINGS:"; echo "$warn"; }
grep -q 'DONE 0 failed' "$out" && [ -z "$warn" ]
