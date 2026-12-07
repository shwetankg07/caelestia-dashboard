pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../config"
import "../config/settings.js" as Settings
import "../utils"
import "weather.js" as WeatherModel

Singleton {
    id: root

    property string city
    property string loc
    property var cc
    property list<var> forecast
    property list<var> hourlyForecast

    property bool ipApiRequestPending: false
    property bool citiesLoaded: false
    property string pendingCoords

    readonly property string icon: cc ? Icons.getWeatherIcon(cc.weatherCode) : "cloud_alert"
    readonly property string description: cc ? getWeatherCondition(cc.weatherCode) : Tr.tr("No weather")
    readonly property string temp: formatTemp(cc?.tempC)
    readonly property string feelsLike: formatTemp(cc?.feelsLikeC)
    readonly property int humidity: cc?.humidity ?? 0
    readonly property real windSpeed: cc?.windSpeed ?? 0
    readonly property string sunrise: cc ? Tr.formatDateTime(new Date(cc.sunrise), Units.twelveHourClock ? "h:mm A" : "h:mm") : "--:--"
    readonly property string sunset: cc ? Tr.formatDateTime(new Date(cc.sunset), Units.twelveHourClock ? "h:mm A" : "h:mm") : "--:--"

    readonly property var cachedCities: new Map()

    function formatTemp(temp: var, compact = false): string {
        const unit = GlobalConfig.services.weatherUnits;
        const value = temp !== undefined ? Math.round(Units.toTemperature(temp, unit)) : "--";
        return Units.formatTemp(value, unit, compact);
    }

    // No location and no auto-locate opt-in (see config/settings.js): no lookups at all.
    function clearWeather(): void {
        loc = "";
        city = "";
        cc = null;
        forecast = [];
        hourlyForecast = [];
    }

    function reload(): void {
        const configLocation = GlobalConfig.services.weatherLocation;
        const plan = Settings.weatherPlan(configLocation, UserSettings.weatherAutoLocate);

        if (plan === "off") {
            clearWeather();
        } else if (plan === "coords") {
            loc = configLocation.split(",").map(s => s.trim()).join(",");
            fetchCityFromCoords(loc);
        } else if (plan === "city") {
            fetchCoordsFromCity(configLocation);
        } else if ((!loc || timer.elapsed() > 900) && !ipApiRequestPending) {
            ipApiRequestPending = true;

            Requests.get("https://ipwho.is/?fields=success,message,city,latitude,longitude", text => {
                ipApiRequestPending = false;

                // The settings may have changed while this request was in flight.
                if (Settings.weatherPlan(GlobalConfig.services.weatherLocation, UserSettings.weatherAutoLocate) !== "auto")
                    return;

                let response;
                try {
                    response = JSON.parse(text);
                } catch (error) {
                    console.warn(lc, `Unable to parse response from ipwho.is: ${error}`);
                    return;
                }

                const lat = Number(response.latitude);
                const lon = Number(response.longitude);

                if (response.success !== true || !Number.isFinite(lat) || !Number.isFinite(lon)) {
                    console.warn(lc, `ipwho.is lookup failed: ${response.message ?? "invalid response"}`);
                    return;
                }

                city = fixCityName(String(response.city ?? "").slice(0, 100));
                timer.restart();
                loc = `${lat},${lon}`;
            }, error => {
                ipApiRequestPending = false;
                console.warn(lc, `ipwho.is request failed: ${error}`);
            });
        }
    }

    function fixCityName(cityName: string): string {
        if (!cityName)
            return "";
        const mapping = {
            // Polish
            "Poznan": "Poznań",
            "Wroclaw": "Wrocław",
            "Krakow": "Kraków",
            "Gdansk": "Gdańsk",
            "Lodz": "Łódź",
            "Rzeszow": "Rzeszów",
            "Torun": "Toruń",
            "Bialystok": "Białystok",
            "Czestochowa": "Częstochowa",
            "Plock": "Płock",
            "Ruda Slaska": "Ruda Śląska",
            "Dabrowa Gornicza": "Dąbrowa Górnicza",
            "Elblag": "Elbląg",
            "Gorzow Wielkopolski": "Gorzów Wielkopolski",
            "Zielona Gora": "Zielona Góra",
            "Slupsk": "Słupsk",

            // German
            "Munchen": "München",
            "Koln": "Köln",
            "Dusseldorf": "Düsseldorf",
            "Nurnberg": "Nürnberg",

            // French & Spanish & Portuguese
            "Sao Paulo": "São Paulo",
            "Montreal": "Montréal",
            "Quebec": "Québec",
            "Bogota": "Bogotá",
            "Medellin": "Medellín",
            "Cordoba": "Córdoba",

            // Turkish
            "Istanbul": "İstanbul",
            "Izmir": "İzmir",

            // Scandinavian & others
            "Malmo": "Malmö",
            "Goteborg": "Göteborg",
            "Zurich": "Zürich",
            "Geneve": "Genève"
        };
        return mapping[cityName] || cityName;
    }

    function cacheCity(coords: string, cityName: string): void {
        cachedCities.set(coords, cityName);
        citiesSaveTimer.restart();
    }

    function fetchCityFromCoords(coords: string): void {
        if (cachedCities.has(coords)) {
            city = cachedCities.get(coords);
            return;
        }

        // Defer until cache is loaded
        if (!citiesLoaded) {
            pendingCoords = coords;
            return;
        }

        const [lat, lon] = coords.split(",").map(s => s.trim());
        const lang = Tr.locale.name.split("_")[0] || "en";

        const nominatimUrl = `https://nominatim.openstreetmap.org/reverse?lat=${lat}&lon=${lon}&format=geocodejson&accept-language=${lang}`;
        const nominatimHeaders = {
            "User-Agent": `caelestia-shell/${CUtils.version} (+https://github.com/caelestia-dots/shell)`
        };

        Requests.get(nominatimUrl, text => {
            let geo;
            try {
                geo = JSON.parse(text).features?.[0]?.properties.geocoding;
            } catch (error) {
                console.warn(lc, `Unable to parse response from nominatim: ${error}`);
                city = Tr.trCtx("Unknown city", "weather location unavailable");
                return;
            }

            if (geo) {
                const geoCity = geo.type === "city" ? geo.name : geo.city;
                if (geoCity) {
                    city = fixCityName(geoCity);
                    cacheCity(coords, city);
                    return;
                }
            }

            console.warn(lc, "No locality in nominatim response");
            city = Tr.trCtx("Unknown city", "weather location unavailable");
        }, error => {
            console.warn(lc, `Nominatim request failed: ${error}`);
            city = Tr.trCtx("Unknown city", "weather location unavailable");
        }, nominatimHeaders);
    }

    function fetchCoordsFromCity(cityName: string): void {
        const lang = Tr.locale.name.split("_")[0] || "en";
        const url = `https://geocoding-api.open-meteo.com/v1/search?name=${encodeURIComponent(cityName)}&count=1&language=${lang}&format=json`;

        Requests.get(url, text => {
            let json = {};
            try {
                json = JSON.parse(text);
            } catch (error) {
                console.warn(lc, `Unable to parse response from the geocoder: ${error}`);
            }
            const result = Array.isArray(json.results) ? json.results[0] : null;
            if (result && Number.isFinite(Number(result.latitude)) && Number.isFinite(Number(result.longitude))) {
                loc = Number(result.latitude) + "," + Number(result.longitude);
                city = fixCityName(String(result.name ?? "").slice(0, 100));
            } else {
                // Not found: stop here. Calling reload() again would search for the same city forever.
                console.warn(lc, `No place called "${cityName}"`);
                clearWeather();
            }
        }, error => console.warn(lc, `Geocoding request failed: ${error}`));
    }

    function fetchWeatherData(): void {
        const url = getWeatherUrl();
        if (url === "")
            return;

        Requests.get(url, text => {
            let json = null;
            try {
                json = JSON.parse(text);
            } catch (error) {
                console.warn(lc, `Unable to parse response from Open-Meteo: ${error}`);
                return;
            }
            const model = WeatherModel.build(json, new Date(), code => Icons.getWeatherIcon(code));
            if (!model)
                return;
            cc = model.cc;
            forecast = model.daily;
            hourlyForecast = model.hourly;
        }, error => console.warn(lc, `Open-Meteo request failed: ${error}`));
    }

    function getWeatherUrl(): string {
        if (!loc || loc.indexOf(",") === -1)
            return "";

        const [lat, lon] = loc.split(",").map(s => s.trim());
        const baseUrl = "https://api.open-meteo.com/v1/forecast";
        const params = ["latitude=" + lat, "longitude=" + lon, "hourly=weather_code,temperature_2m,precipitation_probability", "daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset", "current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,wind_speed_10m", "timezone=auto", "forecast_days=7"];

        return baseUrl + "?" + params.join("&");
    }

    function getWeatherCondition(code: string): string {
        const conditions = {
            "0": Tr.tr("Clear"),
            "1": Tr.tr("Clear"),
            "2": Tr.tr("Partly cloudy"),
            "3": Tr.tr("Overcast"),
            "45": Tr.tr("Fog"),
            "48": Tr.tr("Fog"),
            "51": Tr.tr("Drizzle"),
            "53": Tr.tr("Drizzle"),
            "55": Tr.tr("Drizzle"),
            "56": Tr.tr("Freezing drizzle"),
            "57": Tr.tr("Freezing drizzle"),
            "61": Tr.tr("Light rain"),
            "63": Tr.tr("Rain"),
            "65": Tr.tr("Heavy rain"),
            "66": Tr.tr("Light rain"),
            "67": Tr.tr("Heavy rain"),
            "71": Tr.tr("Light snow"),
            "73": Tr.tr("Snow"),
            "75": Tr.tr("Heavy snow"),
            "77": Tr.tr("Snow"),
            "80": Tr.tr("Light rain"),
            "81": Tr.tr("Rain"),
            "82": Tr.tr("Heavy rain"),
            "85": Tr.tr("Light snow showers"),
            "86": Tr.tr("Heavy snow showers"),
            "95": Tr.tr("Thunderstorm"),
            "96": Tr.tr("Thunderstorm with hail"),
            "99": Tr.tr("Thunderstorm with hail")
        };
        return conditions[code] || Tr.trCtx("Unknown", "weather condition");
    }

    onLocChanged: fetchWeatherData()
    onCitiesLoadedChanged: {
        if (!citiesLoaded || !pendingCoords)
            return;

        const coords = pendingCoords;
        pendingCoords = "";
        fetchCityFromCoords(coords);
    }

    Connections {
        function onWeatherLocationChanged(): void {
            root.reload();
        }

        target: GlobalConfig.services
    }

    Connections {
        function onWeatherAutoLocateChanged(): void {
            root.reload();
        }

        target: UserSettings
    }

    Timer {
        interval: 3600000 // 1 hour
        running: true
        repeat: true
        onTriggered: fetchWeatherData()
    }

    Timer {
        id: citiesSaveTimer

        interval: 1000
        onTriggered: {
            if (!root.citiesLoaded)
                return;

            const data = {};
            root.cachedCities.forEach((cityName, coords) => data[coords] = cityName);
            citiesStorage.setText(JSON.stringify(data));
        }
    }

    ElapsedTimer {
        id: timer
    }

    FileView {
        id: citiesStorage

        printErrors: false
        path: `${Paths.cache}/cities.json`
        onLoaded: {
            try {
                const data = JSON.parse(text());
                for (const [coords, cityName] of Object.entries(data))
                    if (!root.cachedCities.has(coords))
                        root.cachedCities.set(coords, cityName);
            } catch (error) {
                console.warn(lc, `Unable to parse cached cities: ${error}`);
            }

            root.citiesLoaded = true;
        }
        onLoadFailed: err => {
            root.citiesLoaded = true;
            if (err === FileViewError.FileNotFound)
                Qt.callLater(() => setText("{}"));
            else
                console.warn(lc, `Unable to load cached cities: ${err}`);
        }
    }

    LoggingCategory {
        id: lc

        name: "caelestia.qml.services.weather"
        defaultLogLevel: LoggingCategory.Info
    }
}
