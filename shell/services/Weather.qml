pragma Singleton
import QtQuick
import Quickshell
import qs.config

// Weather from Open-Meteo (free, no account). Only the city name you set is sent.
Singleton {
    id: root
    property bool ready: false
    property string place: ""
    property string error: ""
    property real temperature: 0
    property int code: 0
    property bool day: true
    property var days: []   // [{ date, code, high, low }]
    readonly property string unit: Config.weather.units === "fahrenheit" ? "°F" : "°C"
    readonly property string icon: iconFor(code, day)
    readonly property string description: describe(code)

    readonly property string city: Config.weather.city.trim()
    onCityChanged: refresh()
    readonly property string units: Config.weather.units
    onUnitsChanged: refresh()
    Timer { interval: 30 * 60 * 1000; running: root.city !== ""; repeat: true; onTriggered: root.refresh() }
    Component.onCompleted: refresh()

    function get(url, done) {
        const xhr = new XMLHttpRequest();
        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (xhr.status !== 200) return root.error = "Couldn't reach the weather service";
            try { done(JSON.parse(xhr.responseText)); } catch (e) { root.error = "Unexpected weather data"; }
        };
        xhr.open("GET", url);
        xhr.send();
    }
    function refresh() {
        ready = false;
        error = "";
        if (!city) return;
        get("https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + encodeURIComponent(city), geo => {
            const p = geo.results?.[0];
            if (!p) return root.error = "No place called " + city;
            root.place = p.name;
            get(`https://api.open-meteo.com/v1/forecast?latitude=${p.latitude}&longitude=${p.longitude}`
                + "&current=temperature_2m,weather_code,is_day&daily=weather_code,temperature_2m_max,temperature_2m_min"
                + "&forecast_days=4&timezone=auto&temperature_unit=" + Config.weather.units, w => {
                root.temperature = w.current.temperature_2m;
                root.code = w.current.weather_code;
                root.day = w.current.is_day === 1;
                root.days = w.daily.time.map((t, i) => ({ date: t, code: w.daily.weather_code[i],
                    high: w.daily.temperature_2m_max[i], low: w.daily.temperature_2m_min[i] }));
                root.ready = true;
            });
        });
    }
    // Weather codes: https://open-meteo.com/en/docs (WMO)
    function iconFor(c: int, isDay: bool): string {
        if (c === 0) return isDay ? "clear_day" : "clear_night";
        if (c <= 2) return isDay ? "partly_cloudy_day" : "partly_cloudy_night";
        if (c === 3) return "cloud";
        if (c <= 48) return "foggy";
        if (c <= 67 || (c >= 80 && c <= 82)) return "rainy";
        if (c <= 77 || c === 85 || c === 86) return "weather_snowy";
        return "thunderstorm";
    }
    function describe(c: int): string {
        return c === 0 ? "Clear" : c <= 2 ? "Partly cloudy" : c === 3 ? "Cloudy" : c <= 48 ? "Fog"
            : c <= 57 ? "Drizzle" : c <= 67 ? "Rain" : c <= 77 ? "Snow" : c <= 82 ? "Showers"
            : c <= 86 ? "Snow showers" : "Thunderstorm";
    }
}
