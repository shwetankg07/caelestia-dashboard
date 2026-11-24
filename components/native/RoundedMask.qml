import QtQuick
import QtQuick.Effects

// QML stand-in for Caelestia's C++ RoundedMask: draws `source` clipped to a rectangle with
// per-corner radii, over a fill of `color`.
Item {
  id: root

  property Item source
  property real topLeftRadius
  property real topRightRadius
  property real bottomRightRadius
  property real bottomLeftRadius
  property color color: "transparent"

  Rectangle {
    anchors.fill: parent
    color: root.color
    topLeftRadius: root.topLeftRadius
    topRightRadius: root.topRightRadius
    bottomRightRadius: root.bottomRightRadius
    bottomLeftRadius: root.bottomLeftRadius
  }

  MultiEffect {
    anchors.fill: parent
    source: root.source
    maskEnabled: true
    maskSource: mask
    maskThresholdMin: 0.5
    maskSpreadAtMin: 1
  }

  Rectangle {
    id: mask

    anchors.fill: parent
    visible: false
    layer.enabled: true
    topLeftRadius: root.topLeftRadius
    topRightRadius: root.topRightRadius
    bottomRightRadius: root.bottomRightRadius
    bottomLeftRadius: root.bottomLeftRadius
  }
}
