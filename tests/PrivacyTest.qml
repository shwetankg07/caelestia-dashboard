import QtQuick
import "../config"
import "../services"
import "../config/settings.js" as Settings
import "../services/weather.js" as WeatherModel

// The marketplace review fixes: opt-in network lookups, HTTPS only, bounded weather models.
QtObject {
  function run(t) {
    const d = Settings.parse("")
    t.check("no file means weather off", d.weatherLocation === "" && d.weatherAutoLocate === false)
    t.check("no file means online lyrics off", d.onlineLyrics === false)
    t.check("no file means no lock previews", d.lockNotificationPreviews === false)
    t.check("broken JSON falls back to defaults", Settings.parse("{oops").onlineLyrics === false)
    t.check("a JSON array falls back to defaults", Settings.parse("[1,2]").weatherAutoLocate === false)
    t.check("wrong types are ignored", Settings.parse('{"onlineLyrics":"yes","weatherAutoLocate":1}').onlineLyrics === false)
    const on = Settings.parse('{"weatherLocation":"  Pune ","weatherAutoLocate":true,"onlineLyrics":true,"lockNotificationPreviews":true}')
    t.check("opt-ins are read", on.weatherAutoLocate && on.onlineLyrics && on.lockNotificationPreviews)
    t.check("location is trimmed", on.weatherLocation === "Pune", on.weatherLocation)
    t.check("location is capped at 200 chars", Settings.parse(JSON.stringify({ weatherLocation: "x".repeat(500) })).weatherLocation.length === 200)

    t.check("empty location without opt-in is off", Settings.weatherPlan("", false) === "off")
    t.check("empty location with opt-in is auto", Settings.weatherPlan("", true) === "auto")
    t.check("lat,lon is coords", Settings.weatherPlan("12.9, 77.6", false) === "coords")
    t.check("a city name is city", Settings.weatherPlan("New Delhi", true) === "city")
    t.check("a name with a comma is still a city", Settings.weatherPlan("Paris, France", false) === "city")

    const day = i => `2026-12-${String(10 + i).padStart(2, "0")}`
    const many = n => Array.from({ length: n }, (_, i) => i)
    const big = {
      current: { weather_code: 1, temperature_2m: 20 },
      daily: { time: many(400).map(i => day(i % 20)), weather_code: many(400), temperature_2m_max: many(400), temperature_2m_min: many(400), sunrise: ["2026-12-10T06:30"], sunset: ["2026-12-10T18:00"] },
      hourly: { time: many(5000).map(i => `2030-01-01T${String(i % 24).padStart(2, "0")}:00`), temperature_2m: many(5000), precipitation_probability: many(5000), weather_code: many(5000) }
    }
    const m = WeatherModel.build(big, new Date(2026, 0, 1), c => "icon" + c)
    t.check("daily forecast is capped at 7", m.daily.length === 7, m.daily.length)
    t.check("hourly forecast is capped at 48", m.hourly.length === 48, m.hourly.length)
    t.check("sunrise is read", m.cc.sunrise === "2026-12-10 06:30", m.cc.sunrise)
    t.check("a reply without current is ignored", WeatherModel.build({ daily: {} }, new Date(), c => c) === null)
    const junk = WeatherModel.build({ current: {}, daily: { time: "nope", sunrise: 5 }, hourly: { time: { a: 1 } } }, new Date(), c => c)
    t.check("non-array fields give empty models, not a crash", junk && junk.daily.length === 0 && junk.hourly.length === 0)

    // The test root has no ~/.config/omarchy/caelestia.json opt-ins unless the tester made one.
    if (!UserSettings.weatherAutoLocate && UserSettings.weatherLocation === "") {
      Weather.reload()
      t.check("with no settings, reload makes no lookup", !Weather.ipApiRequestPending && Weather.loc === "" && Weather.cc === null)
    } else {
      t.info("skipped the no-settings weather check: this machine has weather opt-ins")
    }

    let refused = ""
    Requests.get("http://ip-api.com/json", () => { refused = "sent" }, e => { refused = e })
    t.check("plain HTTP is refused", refused === "Only HTTPS is allowed", refused)
    t.check("requests time out after 10 s", Requests.timeoutMs === 10000)
    t.check("responses are capped at 512 KiB", Requests.maxBytes === 512 * 1024)
  }
}
