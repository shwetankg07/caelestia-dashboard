.pragma library

// Builds the weather models from an Open-Meteo reply with fixed upper bounds, so a
// broken or hostile reply cannot grow them past what the dashboard and lock show.
var maxDays = 7
var maxHours = 48

function arr(v) { return Array.isArray(v) ? v : [] }

// Returns { cc, daily: [...], hourly: [...] } or null if the reply is not usable.
// icon(code) maps a weather code to an icon name; now is a Date.
function build(json, now, icon) {
  if (!json || typeof json !== "object" || !json.current || !json.daily) return null
  var c = json.current, d = json.daily, h = json.hourly || {}

  var sunrise = arr(d.sunrise), sunset = arr(d.sunset)
  var cc = {
    weatherCode: c.weather_code,
    tempC: c.temperature_2m,
    feelsLikeC: c.apparent_temperature,
    humidity: c.relative_humidity_2m,
    windSpeed: c.wind_speed_10m,
    isDay: c.is_day,
    sunrise: String(sunrise[0] || "").replace("T", " "),
    sunset: String(sunset[0] || "").replace("T", " ")
  }

  var daily = []
  var days = arr(d.time)
  for (var i = 0; i < days.length && daily.length < maxDays; i++) {
    var code = arr(d.weather_code)[i]
    daily.push({
      date: String(days[i]).replace(/-/g, "/"),
      maxTempC: arr(d.temperature_2m_max)[i],
      minTempC: arr(d.temperature_2m_min)[i],
      weatherCode: code,
      icon: icon(code)
    })
  }

  var hourly = []
  var hours = arr(h.time)
  for (var j = 0; j < hours.length && hourly.length < maxHours; j++) {
    var time = new Date(String(hours[j]).replace("T", " "))
    if (isNaN(time.getTime()) || time < now) continue
    var hcode = arr(h.weather_code)[j]
    hourly.push({
      timestamp: hours[j],
      hour: time.getHours(),
      tempC: Math.round(arr(h.temperature_2m)[j]),
      precipChance: arr(h.precipitation_probability)[j],
      weatherCode: hcode,
      icon: icon(hcode)
    })
  }

  return { cc: cc, daily: daily, hourly: hourly }
}
