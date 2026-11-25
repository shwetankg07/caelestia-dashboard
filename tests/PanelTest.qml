import QtQuick
import Quickshell
import "../components"

// The drawn panel: opens fully, centred, joins the bar edge, renders to
// tests/out/panel.png, and hides once it has closed.
Item {
  id: root
  property bool async: true

  // A plain window, which the offscreen platform can render; PanelWindow needs Wayland.
  FloatingWindow { id: host; visible: true; implicitWidth: 1920; implicitHeight: 1000; color: "#000000" }
  ScreenState { id: state; modelData: null }

  function run(t) {
    const c = Qt.createComponent(Qt.resolvedUrl("../DashboardPanel.qml"))
    t.check("DashboardPanel loads", c.status === Component.Ready, c.errorString().trim().slice(0, 300))
    if (c.status !== Component.Ready) { t.finish(); return }
    const p = c.createObject(host.contentItem, { screenState: state, width: 1920, height: 1000 })
    t.check("hidden while closed", p.shown === 0 && !p.card.visible, p.shown)
    state.dashboard = true
    later(1200, () => {
      t.check("card fully drawn", p.shown > 100 && Math.abs(p.shown - p.card.height) < 1, p.shown + " vs " + p.card.height)
      t.check("card centred", Math.abs(p.card.x + p.card.width / 2 - 960) < 1, p.card.x)
      t.check("shape spans the card plus both corners", Math.abs(p.region.width - p.card.width - 2 * p.rr) < 1 && p.rr > 0, p.region.width)
      t.check("shape starts at the bar edge", p.region.y === 0, p.region.y)
      p.grabToImage(r => {
        t.check("renders", r.saveToFile(Quickshell.shellDir + "/p/tests/out/panel.png"))
        state.dashboard = false
        later(1200, () => { t.check("hidden after close", p.shown === 0 && !p.card.visible, p.shown); t.finish() })
      })
    })
  }

  function later(ms, f) {
    const tm = Qt.createQmlObject("import QtQuick; Timer {}", root)
    tm.interval = ms
    tm.triggered.connect(f)
    tm.start()
  }
}
