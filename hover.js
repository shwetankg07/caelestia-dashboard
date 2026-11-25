.pragma library

// Hover state for the dashboard: open on the clock, stay open while the mouse is on
// the clock or the panel, close graceMs after it leaves both.
var graceMs = 150

function initial() {
  return { mode: "closed", overClock: false, overPanel: false }
}

function next(s, ev) {
  var oc = s.overClock, op = s.overPanel, mode = s.mode
  if (ev === "enterClock") { oc = true; mode = "open" }
  else if (ev === "leaveClock") oc = false
  else if (ev === "enterPanel") { op = true; if (mode === "closing") mode = "open" }
  else if (ev === "leavePanel") op = false
  else if (ev === "timeout") { if (mode === "closing") mode = "closed" }
  else if (ev === "toggle") mode = mode === "closed" ? "open" : "closed"
  if (mode === "open" && !oc && !op && (ev === "leaveClock" || ev === "leavePanel")) mode = "closing"
  return { mode: mode, overClock: oc, overPanel: op }
}
