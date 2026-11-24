import QtQuick
import "../config"

// QML stand-in for Caelestia's Visual (plugin/src/Caelestia/Multimedia/Visual.qml): an image
// that fades in once loaded. GIFs play; video files are not supported in this port.
Item {
  id: root

  property string source
  property int fillMode: VisualSource.Stretch
  property bool playing: true
  property bool animate: true
  readonly property bool animated: /\.gif$/i.test(source)
  readonly property int type: source === "" ? VisualSource.Unknown : animated ? VisualSource.Live : VisualSource.Still
  readonly property bool ready: (animated ? gif.status : image.status) === Image.Ready

  opacity: !animate || ready ? 1 : 0

  Behavior on opacity {
    NumberAnimation {
      duration: Tokens.anim.durations.expressiveDefaultEffects
      easing: Tokens.anim.expressiveDefaultEffects
    }
  }

  Image {
    id: image

    anchors.fill: parent
    visible: !root.animated
    source: root.animated ? "" : root.source
    sourceSize: Qt.size(root.width * 2, root.height * 2)
    asynchronous: true
    fillMode: root.fillMode
  }

  AnimatedImage {
    id: gif

    anchors.fill: parent
    visible: root.animated
    source: root.animated ? root.source : ""
    playing: root.playing
    asynchronous: true
    fillMode: root.fillMode
  }
}
