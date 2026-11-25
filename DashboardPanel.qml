import QtQuick
import QtQuick.Shapes
import qs.Commons as Commons
import "config"
import "components"
import "modules/dashboard" as Dash

// Caelestia's dashboard drawer. The card and its two concave corners are one shape
// that grows down from the bar's bottom edge (y = 0) as the Wrapper slides in.
Item {
  id: root

  required property ScreenState screenState
  readonly property alias card: wrapper
  readonly property alias region: bg
  // How much of the card is below the bar edge right now.
  readonly property real shown: Math.max(0, wrapper.y + wrapper.height)
  readonly property real rr: Math.min(Tokens.rounding.extraLarge, shown / 2)

  implicitHeight: wrapper.implicitHeight

  Shape {
    id: bg
    readonly property real w: wrapper.width
    readonly property real h: root.shown
    readonly property real r: root.rr

    x: wrapper.x - r
    width: w + 2 * r
    height: h
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      fillColor: Commons.Color.bar.background
      strokeWidth: -1
      startX: 0
      startY: 0
      PathArc { x: bg.r; y: bg.r; radiusX: bg.r; radiusY: bg.r }
      PathLine { x: bg.r; y: bg.h - bg.r }
      PathArc { x: 2 * bg.r; y: bg.h; radiusX: bg.r; radiusY: bg.r; direction: PathArc.Counterclockwise }
      PathLine { x: bg.w; y: bg.h }
      PathArc { x: bg.w + bg.r; y: bg.h - bg.r; radiusX: bg.r; radiusY: bg.r; direction: PathArc.Counterclockwise }
      PathLine { x: bg.w + bg.r; y: bg.r }
      PathArc { x: bg.w + 2 * bg.r; y: 0; radiusX: bg.r; radiusY: bg.r }
      PathLine { x: 0; y: 0 }
    }
  }

  Dash.Wrapper {
    id: wrapper
    screenState: root.screenState
    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter
  }
}
