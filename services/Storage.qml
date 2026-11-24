pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../config"
import "../utils/sysparse.js" as Sys

// QML stand-in for Caelestia's C++ Storage service: one entry per physical disk (bytes).
Singleton {
  id: root

  property int refCount: 0
  readonly property bool polling: refCount > 0
  property var disks: []
  property var manualPrimaryDisk: null
  readonly property var primaryDisk: manualPrimaryDisk && disks.some(d => d.mount === manualPrimaryDisk.mount)
    ? disks.find(d => d.mount === manualPrimaryDisk.mount) : (disks.length ? disks[0] : null)
  readonly property real percentage: {
    let used = 0, total = 0
    for (const d of disks) { used += d.used; total += d.total }
    return total > 0 ? used / total : 0
  }

  Timer {
    interval: Config.dashboard.resourceUpdateInterval
    running: root.polling
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!lsblk.running) lsblk.running = true
  }

  Process {
    id: lsblk
    command: ["lsblk", "-J", "-b", "-o", "NAME,TYPE,FSSIZE,FSAVAIL,MOUNTPOINTS"]
    stdout: StdioCollector {
      onStreamFinished: {
        try { root.disks = Sys.disksFromLsblk(JSON.parse(text)) } catch (e) {}
      }
    }
  }
}
