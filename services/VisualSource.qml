import QtQuick

// The enums of Caelestia's C++ VisualSource. FillMode matches Image.fillMode's values.
QtObject {
  enum Type { Unknown, Still, Live }
  enum FillMode { Stretch, PreserveAspectFit, PreserveAspectCrop }
}
