import QtQuick

// Stand-in for Caelestia's C++ BlobRect: a plain rounded rectangle in its group's colour.
// The spring deformation and merging with neighbours are not reproduced.
Rectangle {
  property QtObject group
  property real stiffness
  property real damping
  property real deformScale
  property list<Item> exclude
  property list<Item> excludeCorners

  color: group ? group.color : "transparent"
}
