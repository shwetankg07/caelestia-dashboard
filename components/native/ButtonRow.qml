import QtQuick
import "buttonrow.js" as Layout

// QML stand-in for Caelestia's C++ ButtonRow: lays its visible children out in a row, fill
// items sharing the free width, and lets a morphing button push its neighbours.
Item {
  id: root

  property real spacing: 0

  readonly property var laidOut: children.filter(c => c.visible && !(c instanceof Repeater))
  readonly property var inputs: laidOut.map(c => ({
    iw: c.implicitWidth,
    ih: c.implicitHeight,
    fill: c.fillWidth === undefined ? undefined : !!c.fillWidth,
    exp: Number(c.shapeMorphExpansion) || 0
  }))
  readonly property var result: Layout.layout(inputs, width, spacing)

  implicitWidth: result.implicitWidth
  implicitHeight: result.implicitHeight

  onResultChanged: {
    for (let i = 0; i < laidOut.length && i < result.items.length; i++) {
      const c = laidOut[i], r = result.items[i]
      c.x = r.x
      c.y = 0
      c.width = r.width
      c.height = r.height
    }
  }
}
