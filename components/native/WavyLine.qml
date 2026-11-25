import QtQuick
import "wavy.js" as Wavy

// QML stand-in for Caelestia's C++ WavyLine: a sine wave along a line or an arc.
// Painted like the original (a QQuickPaintedItem), so an animating wave is a cheap
// repaint, not a shape re-traced every frame.
Canvas {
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
    return pathType === WavyLine.Arc ? Wavy.arcPoints(p) : Wavy.linearPoints(p)
  }

  onPointsChanged: requestPaint()
  onColorChanged: requestPaint()

  onPaint: {
    const ctx = getContext("2d")
    ctx.reset()
    if (points.length < 2) return
    ctx.strokeStyle = color
    ctx.lineWidth = lineWidth
    ctx.lineCap = "round"
    ctx.lineJoin = "round"
    ctx.beginPath()
    ctx.moveTo(points[0].x, points[0].y)
    for (let i = 1; i < points.length; i++) ctx.lineTo(points[i].x, points[i].y)
    ctx.stroke()
  }
}
