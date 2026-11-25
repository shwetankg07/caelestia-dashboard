import QtQuick
import QtQuick.Shapes
import qs.Commons as Commons
import "config"
import "components"
import "modules/dashboard" as Dash

// Caelestia's dashboard drawer. The card slides down from the bar's bottom edge (y = 0);
// two concave corners stay pinned to that edge where the card meets the bar.
// Only plain rectangles move per frame; the corner shapes never change.
Item {
  id: root

  required property ScreenState screenState
  readonly property alias card: wrapper
  readonly property alias region: region
  // How much of the card is below the bar edge right now.
  readonly property real shown: Math.max(0, wrapper.y + wrapper.height)
  readonly property real rr: Tokens.rounding.extraLarge

  implicitHeight: wrapper.implicitHeight

  // The drawn area, for the window's input mask.
  Item { id: region; x: wrapper.x - root.rr; width: wrapper.width + 2 * root.rr; height: root.shown }

  Item {
    anchors.fill: region
    clip: true
    visible: root.shown > 0

    Corner { x: 0 }
    Corner { x: parent.width - width; mirror: true }
  }

  Rectangle {
    x: wrapper.x
    y: wrapper.y
    width: wrapper.width
    height: wrapper.height
    color: Commons.Color.bar.background
    bottomLeftRadius: root.rr
    bottomRightRadius: root.rr
  }

  Dash.Wrapper {
    id: wrapper
    screenState: root.screenState
    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter
  }

  // A concave fillet: fills the square except a quarter circle centred on its bottom outer corner.
  component Corner: Shape {
    property bool mirror: false
    width: root.rr
    height: root.rr
    preferredRendererType: Shape.CurveRenderer
    transform: Scale { origin.x: root.rr / 2; xScale: mirror ? -1 : 1 }

    ShapePath {
      fillColor: Commons.Color.bar.background
      strokeWidth: -1
      startX: 0
      startY: 0
      PathLine { x: root.rr; y: 0 }
      PathLine { x: root.rr; y: root.rr }
      PathArc { x: 0; y: 0; radiusX: root.rr; radiusY: root.rr; direction: PathArc.Counterclockwise }
    }
  }
}
