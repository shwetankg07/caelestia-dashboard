import QtQuick
import Quickshell
import Quickshell.Io
import "../config"

// QML stand-in for Caelestia's C++ CavaProvider: runs the cava CLI (config/cava.conf) while
// anything holds it, and applies Caelestia's monstercat filter to each frame.
Item {
  id: root

  property int refCount: 0
  property int extraRefs: 0
  property int bars: 60
  property var values: Array(bars).fill(0)
  readonly property bool running: refCount + extraRefs > 0

  signal frame(var values)

  function monstercat(raw) {
    const n = raw.length, out = new Array(n)
    const inv = 1 / 1.5
    let carry = 0
    for (let i = 0; i < n; i++) { carry = Math.max(raw[i], carry * inv); out[i] = carry }
    carry = 0
    for (let i = n - 1; i >= 0; i--) { carry = Math.max(raw[i], carry * inv); out[i] = Math.max(out[i], carry) }
    return out
  }

  onRunningChanged: if (!running) values = Array(bars).fill(0)

  Process {
    running: root.running
    command: ["cava", "-p", CUtils.toLocalFile(Qt.resolvedUrl("../config/cava.conf"))]
    stdout: SplitParser {
      onRead: line => {
        const raw = line.split(";").filter(s => s !== "").map(s => Number(s) / 1000)
        if (raw.length === 0) return
        root.values = root.monstercat(raw)
        root.frame(raw)
      }
    }
  }
}
