.pragma library

// User options for the Caelestia ports, read from ~/.config/omarchy/caelestia.json.
// Everything that reaches the network or shows private data on the lock screen is off
// until the user turns it on there.
var defaults = {
  weatherLocation: "",            // a city name or "lat,lon"; empty means no weather lookup
  weatherAutoLocate: false,       // find the location from your IP address (ipwho.is, HTTPS)
  onlineLyrics: false,            // look up lyrics on LRCLIB and NetEase
  lockNotificationPreviews: false // show notification contents on the lock screen
}

function parse(text) {
  var raw = {}
  try { raw = JSON.parse(String(text || "{}")) } catch (e) { raw = {} }
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) raw = {}
  var out = {}
  for (var key in defaults) {
    var value = raw[key]
    out[key] = typeof value === typeof defaults[key] ? value : defaults[key]
  }
  out.weatherLocation = out.weatherLocation.trim().slice(0, 200)
  return out
}

// How the weather service finds its location: "coords", "city", "auto" or "off".
function weatherPlan(location, autoLocate) {
  var loc = String(location || "").trim()
  if (loc !== "") {
    var parts = loc.split(",")
    if (parts.length === 2 && isFinite(parseFloat(parts[0])) && isFinite(parseFloat(parts[1]))) return "coords"
    return "city"
  }
  return autoLocate === true ? "auto" : "off"
}
