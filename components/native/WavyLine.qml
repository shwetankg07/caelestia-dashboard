import QtQuick
import QtQuick.Shapes
import "wavy.js" as Wavy

// QML stand-in for Caelestia's C++ WavyLine: a sine wave along a line or an arc.
Shape {
  id: root

  enum PathType { Linear, Arc }

  property int lineWidth: 4
  property real amplitudeMultiplier: 0.5
  property int frequency: 6
  property real startX: 0
  property real fullLength: 0
  property color color: "white"
  property real waveProgress: 0
  property int pathType: WavyLine.Linear
  property real startAngle: 0
  property real fullAngle: 360
  property real radius: -1
  property real value: 1

  readonly property var points: {
    const p = { width: width, height: height, lineWidth: lineWidth, amplitudeMultiplier: amplitudeMultiplier, frequency: frequency, startX: startX, fullLength: fullLength, waveProgress: waveProgress, value: value, startAngle: startAngle, fullAngle: fullAngle, radius: radius }
    return (pathType === WavyLine.Arc ? Wavy.arcPoints(p) : Wavy.linearPoints(p)).map(q => Qt.point(q.x, q.y))
  }

  preferredRendererType: Shape.CurveRenderer

  ShapePath {
    strokeColor: root.points.length > 1 ? root.color : "transparent"
    strokeWidth: root.lineWidth
    fillColor: "transparent"
    capStyle: ShapePath.RoundCap
    joinStyle: ShapePath.RoundJoin

    PathPolyline { path: root.points }
  }
}
