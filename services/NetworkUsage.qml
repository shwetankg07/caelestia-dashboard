pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../config"
import "../utils/sysparse.js" as Sys

// QML stand-in for Caelestia's C++ NetworkUsage service (bytes, bytes per second).
Singleton {
  id: root

  property int refCount: 0
  readonly property bool polling: refCount > 0
  property real downloadSpeed: 0
  property real uploadSpeed: 0
  property real downloadTotal: 0
  property real uploadTotal: 0
  readonly property int historyLength: 30
  readonly property CircularBuffer downloadBuffer: CircularBuffer { capacity: root.historyLength + 1 }
  readonly property CircularBuffer uploadBuffer: CircularBuffer { capacity: root.historyLength + 1 }
  property var last: null
  property real lastTime: 0

  onPollingChanged: if (!polling) last = null

  Timer {
    interval: Config.dashboard.resourceUpdateInterval
    running: root.polling
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      dev.reload()
      const now = Date.now()
      const cur = Sys.netBytes(dev.text())
      if (root.last) {
        const rx = Math.max(0, cur.rx - root.last.rx), tx = Math.max(0, cur.tx - root.last.tx)
        const elapsed = (now - root.lastTime) / 1000
        root.downloadTotal += rx
        root.uploadTotal += tx
        if (elapsed > 0) {
          root.downloadSpeed = rx / elapsed
          root.uploadSpeed = tx / elapsed
          root.downloadBuffer.push(root.downloadSpeed)
          root.uploadBuffer.push(root.uploadSpeed)
        }
      }
      root.last = cur
      root.lastTime = now
    }
  }

  FileView { id: dev; path: "/proc/net/dev"; blockLoading: true }
}
