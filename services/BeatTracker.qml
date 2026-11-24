import QtQuick
import "../utils/beat.js" as Beat

// Stand-in for Caelestia's C++ BeatTracker: BPM from kick-drum onsets in cava's bass bars
// (see utils/beat.js). Starts at 120, like Caelestia, and keeps its last good value.
QtObject {
  id: root

  property int refCount: 0
  property real bpm: 120
  property var detector: Beat.detector()
  property var onsets: []
  readonly property double start: Date.now()

  function feed(raw) {
    if (refCount <= 0) return
    const energy = (raw[0] + raw[1] + raw[2]) / 3
    const t = (Date.now() - start) / 1000
    if (!detector.push(energy, t)) return
    onsets = onsets.concat([t]).slice(-8)
    const b = Beat.bpm(onsets)
    if (b !== null) bpm = b
  }
}
