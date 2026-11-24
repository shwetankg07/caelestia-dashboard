pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../config"
import "../utils/sysparse.js" as Sys

// QML stand-in for Caelestia's C++ Memory service (KiB).
Singleton {
  id: root

  property int refCount: 0
  readonly property bool polling: refCount > 0
  property real used: 0
  property real total: 0
  readonly property real percentage: total > 0 ? used / total : 0

  Timer {
    interval: Config.dashboard.resourceUpdateInterval
    running: root.polling
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      info.reload()
      const m = Sys.memInfo(info.text())
      root.used = m.used
      root.total = m.total
    }
  }

  FileView { id: info; path: "/proc/meminfo"; blockLoading: true }
}
