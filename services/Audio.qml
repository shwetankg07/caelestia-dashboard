pragma Singleton

import QtQuick
import Quickshell
import "../config"

// Port: the two parts of Caelestia's Audio service the dashboard reads. Its device switching,
// volume handling and toasts are left out; Omarchy has its own.
Singleton {
  id: root

  readonly property alias cava: cava
  readonly property alias beatTracker: beatTracker

  CavaProvider {
    id: cava

    bars: GlobalConfig.services.visualiserBars
    extraRefs: beatTracker.refCount
    onFrame: raw => beatTracker.feed(raw)
  }

  BeatTracker {
    id: beatTracker
  }
}
