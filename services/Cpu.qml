pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../config"
import "../utils/sysparse.js" as Sys

// QML stand-in for Caelestia's C++ Cpu service.
Singleton {
  id: root

  property int refCount: 0
  readonly property bool polling: refCount > 0
  property string name: ""
  property real percentage: 0
  property real temperature: 0
  property var lastTimes: null
  property string tempPath: ""

  function tick() {
    stat.reload()
    const times = Sys.cpuTimes(stat.text())
    if (times) {
      if (lastTimes) percentage = Sys.cpuPercent(lastTimes, times)
      lastTimes = times
    }
    if (tempPath !== "") {
      temp.reload()
      const milli = Number(String(temp.text()).trim())
      temperature = isFinite(milli) ? milli / 1000 : 0
    }
  }

  Timer {
    interval: Config.dashboard.resourceUpdateInterval
    running: root.polling
    repeat: true
    triggeredOnStart: true
    onTriggered: root.tick()
  }

  FileView { id: stat; path: "/proc/stat"; blockLoading: true }
  FileView { id: temp; path: root.tempPath === "" ? "" : root.tempPath + "/temp1_input"; blockLoading: true }

  FileView {
    path: "/proc/cpuinfo"
    blockLoading: true
    onLoaded: {
      const m = /^model name\s*:\s*(.+)$/m.exec(text())
      if (m) root.name = Sys.cleanName(m[1].replace(/\bCPU\b|\bProcessor\b|@.*$|\d+(st|nd|rd|th) Gen\b/gi, ""))
    }
  }

  Process {
    running: true
    command: ["sh", "-c", "for h in /sys/class/hwmon/hwmon*; do printf '%s %s\\n' \"$h\" \"$(cat \"$h/name\")\"; done"]
    stdout: StdioCollector {
      onStreamFinished: root.tempPath = Sys.pickCpuTempHwmon(text.trim().split("\n").map(l => ({ path: l.split(" ")[0], name: l.split(" ")[1] })))
    }
  }
}
