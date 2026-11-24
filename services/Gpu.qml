pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../config"
import "../utils/sysparse.js" as Sys

// QML stand-in for Caelestia's C++ Gpu service, for an NVIDIA GPU. Unlike Caelestia it never
// runs nvidia-smi while the GPU is runtime-suspended, since that would wake it up: the name
// comes from pci.ids and the cached sysfs device id, and usage and temperature stay at 0
// while it sleeps.
Singleton {
  id: root

  property int refCount: 0
  readonly property bool polling: refCount > 0 && devicePath !== ""
  property int type: GpuType.None
  property string name: ""
  property bool detecting: true
  property real percentage: 0
  property real temperature: 0
  property bool asleep: true
  property string devicePath: ""

  Timer {
    interval: Config.dashboard.resourceUpdateInterval
    running: root.polling
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      status.reload()
      root.asleep = !Sys.gpuMayRead(status.text())
      if (root.asleep) { root.percentage = 0; root.temperature = 0 }
      else if (!smi.running) smi.running = true
    }
  }

  FileView { id: status; path: root.devicePath === "" ? "" : root.devicePath + "/power/runtime_status"; blockLoading: true }

  Process {
    id: smi
    command: ["nvidia-smi", "--query-gpu=utilization.gpu,temperature.gpu", "--format=csv,noheader,nounits"]
    stdout: StdioCollector {
      onStreamFinished: {
        const r = Sys.nvidiaSmi(text)
        if (r) { root.percentage = r.percentage; root.temperature = r.temperature }
      }
    }
  }

  // Finds the first NVIDIA display controller and its pci.ids name without touching it.
  Process {
    running: true
    command: ["sh", "-c", "for d in /sys/bus/pci/devices/*; do [ \"$(cat \"$d/vendor\")\" = 0x10de ] || continue; case \"$(cat \"$d/class\")\" in 0x03*) id=$(cut -c3- \"$d/device\"); echo \"$d\"; awk -v id=\"$id\" '/^10de/{v=1;next} /^[0-9a-f]/{v=0} v && $1==id {print; exit}' /usr/share/hwdata/pci.ids; exit;; esac; done"]
    stdout: StdioCollector {
      onStreamFinished: {
        const lines = text.trim().split("\n")
        if (lines[0]) {
          root.devicePath = lines[0]
          root.type = GpuType.Nvidia
          root.name = lines[1] ? Sys.pciBracketName(lines[1]) : "NVIDIA GPU"
        }
        root.detecting = false
      }
    }
  }
}
