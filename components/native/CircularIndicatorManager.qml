import QtQuick
import "indicators.js" as Indicators

// QML stand-in for Caelestia's C++ CircularIndicatorManager.
QtObject {
  id: root

  enum IndeterminateAnimationType { Advance, Retreat }

  property int indeterminateAnimationType: CircularIndicatorManager.Advance
  property real progress: 0
  property real completeEndProgress: 0

  readonly property bool advance: indeterminateAnimationType === CircularIndicatorManager.Advance
  readonly property var frame: advance ? Indicators.advance(progress, completeEndProgress) : Indicators.retreat(progress, completeEndProgress)
  readonly property real startFraction: frame.start
  readonly property real endFraction: frame.end
  readonly property real rotation: advance ? 0 : frame.rotation
  readonly property real duration: advance ? 5400 : 6000
  readonly property real completeEndDuration: advance ? 333 : 500
}
