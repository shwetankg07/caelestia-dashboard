import QtQuick
import "../components"
import "../components/filedialog"

// Each dashboard tab, and the whole Content with each tab selected, must load and build.
Item {
  width: 1400
  height: 900

  readonly property var parts: [
    "dash/User", "dash/SmallWeather", "dash/DateTime", "dash/Calendar", "dash/Resources", "dash/Media",
    "Dash", "Media", "Performance", "WeatherTab", "Tabs", "Content", "Wrapper"
  ]

  ScreenState { id: state; modelData: null }
  FileDialog { id: picker }

  function run(t) {
    for (const name of parts) {
      const c = Qt.createComponent(Qt.resolvedUrl("../modules/dashboard/" + name + ".qml"))
      t.check(name + " loads", c.status === Component.Ready, c.errorString().trim().slice(0, 240))
    }
    const content = Qt.createComponent(Qt.resolvedUrl("../modules/dashboard/Content.qml"))
    if (content.status !== Component.Ready) return
    for (let i = 0; i < 4; i++) {
      state.dashboardTab = i
      const o = content.createObject(this, { screenState: state, facePicker: picker })
      t.check("Content builds on tab " + i, o !== null, content.errorString().trim().slice(0, 240))
      if (o) { t.check("Content on tab " + i + " has a width", o.implicitWidth > 0, o.implicitWidth); o.destroy() }
    }
  }
}
