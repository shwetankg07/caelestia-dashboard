import QtQuick
import "indicators.js" as Indicators

// QML stand-in for Caelestia's C++ LinearIndicatorManager: two disjoint segments.
QtObject {
  id: root

  property real progress: 0
  property real completeEndProgress: 0
  property int gap: 4
  readonly property int duration: 1800
  readonly property int completeEndDuration: 1800

  readonly property var frame: Indicators.linear(progress)
  readonly property LinearIndicatorSegment first: LinearIndicatorSegment {
    startFraction: root.frame[0].start
    endFraction: root.frame[0].end
    gapSize: root.gap
  }
  readonly property LinearIndicatorSegment second: LinearIndicatorSegment {
    startFraction: root.frame[1].start
    endFraction: root.frame[1].end
    gapSize: root.gap
  }
  readonly property list<LinearIndicatorSegment> activeIndicators: [first, second]
}
