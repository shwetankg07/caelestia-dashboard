import QtQuick
import "analyse.js" as Analyse

// QML stand-in for Caelestia's C++ ImageAnalyser: dominant colour and mean luminance of an
// image file or of an item's rendering, scaled down to rescaleSize.
Item {
  id: root

  property string source
  property Item sourceItem
  property int rescaleSize: 64
  property color dominantColour: "black"
  property real luminance: 0

  visible: false
  width: rescaleSize
  height: rescaleSize

  function requestUpdate() {
    if (sourceItem && sourceItem.width > 0 && sourceItem.height > 0)
      sourceItem.grabToImage(r => canvas.analyse(r.url), Qt.size(rescaleSize, rescaleSize))
    else if (source !== "")
      canvas.analyse(source)
  }

  onSourceChanged: requestUpdate()

  Canvas {
    id: canvas

    property string url

    function analyse(u) {
      url = u
      if (isImageLoaded(u)) requestPaint()
      else loadImage(u)
    }

    anchors.fill: parent
    onImageLoaded: requestPaint()
    onPaint: {
      if (url === "" || !isImageLoaded(url)) return
      const ctx = getContext("2d")
      ctx.reset()
      ctx.drawImage(url, 0, 0, width, height)
      const res = Analyse.analyse(ctx.getImageData(0, 0, width, height).data)
      root.dominantColour = Qt.rgba(res.dominant[0] / 255, res.dominant[1] / 255, res.dominant[2] / 255, 1)
      root.luminance = res.luminance
    }
  }
}
