import QtQuick
import QtQuick.Shapes
import "spark.js" as Spark

// QML stand-in for Caelestia's C++ SparklineItem: two filled lines over CircularBuffers.
Item {
  id: root

  property QtObject line1
  property QtObject line2
  property color line1Color: "white"
  property color line2Color: "white"
  property real line1FillAlpha: 0.2
  property real line2FillAlpha: 0.2
  property real maxValue: 1
  property real slideProgress: 0
  property int historyLength: 30
  property real lineWidth: 2

  component Line: Shape {
    id: line

    required property QtObject buffer
    required property color colour
    required property real fillAlpha
    readonly property var pts: buffer ? Spark.points(buffer.values, root.width, root.height, root.historyLength, root.slideProgress, root.maxValue).map(p => Qt.point(p.x, p.y)) : []

    anchors.fill: parent
    visible: pts.length >= 2
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      strokeColor: "transparent"
      fillColor: Qt.alpha(line.colour, line.fillAlpha)
      PathPolyline { path: line.pts.length >= 2 ? line.pts.concat([Qt.point(line.pts[line.pts.length - 1].x, root.height), Qt.point(line.pts[0].x, root.height)]) : [] }
    }
    ShapePath {
      strokeColor: line.colour
      strokeWidth: root.lineWidth
      fillColor: "transparent"
      capStyle: ShapePath.RoundCap
      joinStyle: ShapePath.RoundJoin
      PathPolyline { path: line.pts }
    }
  }

  Line { buffer: root.line1; colour: root.line1Color; fillAlpha: root.line1FillAlpha }
  Line { buffer: root.line2; colour: root.line2Color; fillAlpha: root.line2FillAlpha }
}
