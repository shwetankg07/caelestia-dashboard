import QtQuick
import "../hover.js" as Hover

// When the dashboard opens and closes as the mouse moves between the clock and the panel.
QtObject {
  function run(t) {
    let s = Hover.initial()
    t.check("starts closed", s.mode === "closed")
    s = Hover.next(s, "enterClock")
    t.check("hovering the clock opens it", s.mode === "open")
    s = Hover.next(s, "leaveClock")
    t.check("leaving the clock starts the close grace", s.mode === "closing")
    s = Hover.next(s, "enterPanel")
    t.check("reaching the panel in time keeps it open", s.mode === "open")
    s = Hover.next(s, "leavePanel")
    t.check("leaving the panel starts the grace", s.mode === "closing")
    s = Hover.next(s, "timeout")
    t.check("the grace running out closes it", s.mode === "closed")
    s = Hover.next(Hover.next(Hover.next(Hover.initial(), "enterClock"), "enterPanel"), "leaveClock")
    t.check("still over the panel after leaving the clock stays open", s.mode === "open")
    s = Hover.next(s, "timeout")
    t.check("a stray timeout while open does nothing", s.mode === "open")
    t.check("toggle opens when closed", Hover.next(Hover.initial(), "toggle").mode === "open")
    t.check("toggle closes when open", Hover.next(Hover.next(Hover.initial(), "enterClock"), "toggle").mode === "closed")
    t.check("entering the hidden panel area while closed does not open it", Hover.next(Hover.initial(), "enterPanel").mode === "closed")
    t.check("graceMs is 150", Hover.graceMs === 150)

    const events = ["enterClock", "leaveClock", "enterPanel", "leavePanel", "timeout", "toggle"]
    let ok = true
    for (let run = 0; run < 500; run++) {
      let st = Hover.initial()
      for (let i = 0; i < 5; i++) {
        st = Hover.next(st, events[Math.floor(Math.random() * events.length)])
        if (["closed", "open", "closing"].indexOf(st.mode) < 0 || typeof st.overClock !== "boolean" || typeof st.overPanel !== "boolean") ok = false
        if (st.mode === "closing" && (st.overClock || st.overPanel)) ok = false
      }
    }
    t.check("random event runs keep a valid state", ok)
  }
}
