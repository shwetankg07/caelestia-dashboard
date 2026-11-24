import QtQuick

// Every shared component ported from Caelestia's components/ must load and build.
Item {
  readonly property var components: [
    "Anim", "CAnim", "AnchorAnim", "AnimLoader", "ClipRect", "Logo", "MaterialIcon",
    "ScreenState", "StateLayer", "StyledRect", "StyledText",
    "containers/StyledListView", "containers/StyledFlickable",
    "controls/ButtonBase", "controls/CircularProgress", "controls/CircularIndicator",
    "controls/CustomMouseArea", "controls/IconButton", "controls/LoadingIndicator",
    "controls/Menu", "controls/MenuItem", "controls/SplitButton", "controls/StyledProgressBar",
    "controls/StyledSlider", "controls/StyledScrollBar",
    "effects/ColouredIcon", "effects/Colouriser", "effects/Elevation", "effects/Mask",
    "images/FadeImage", "widgets/CoverArt", "widgets/WavyTopRect", "filedialog/FileDialog"
  ]
  // Required properties some components declare.
  readonly property var props: ({
    "controls/MenuItem": { text: "x" },
    "filedialog/FileDialog": {},
    "ScreenState": { modelData: null },
    "controls/ButtonBase": { implicitWidth: 10, implicitHeight: 10 },
    "controls/StyledScrollBar": { flickable: null },
    "controls/Menu": { attachTo: null },
    "effects/ColouredIcon": { colour: "red" }
  })

  // Built only inside a window in real use; here they are only loaded.
  readonly property var loadOnly: ["controls/Menu"]

  function run(t) {
    for (const name of components) {
      const c = Qt.createComponent(Qt.resolvedUrl("../components/" + name + ".qml"))
      if (c.status !== Component.Ready) { t.check(name + " loads", false, c.errorString().trim()); continue }
      if (loadOnly.indexOf(name) >= 0) { t.check(name + " loads", true); continue }
      const o = c.createObject(this, props[name] || {})
      t.check(name + " builds", o !== null, c.errorString().trim())
      if (o) o.destroy()
    }
  }
}
