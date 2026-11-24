import QtQuick

// Stand-in for Caelestia's C++ BlobGroup. Caelestia merges the rects of a group into one
// gooey shape with a shader; here the group only carries the shared colour.
QtObject {
  property real smoothing
  property color color
  property bool cornerFill: true
}
