import Foundation
import CoreLocation

/// Today's weather via Open-Meteo (free, no key, no entitlement) + CoreLocation.
@MainActor
final class WeatherService: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var weather: Weather?
    @Published var place: String = ""
    private let manager = CLLocationManager()
    private var fetched = false

    override init() { super.init(); manager.delegate = self; manager.desiredAccuracy = kCLLocationAccuracyKilometer }

    func refresh() {
        if ProcessInfo.processInfo.arguments.contains("-demoWeather") {
            weather = Weather(tempC: 18, code: 2, summary: "Partly cloudy 18°C"); place = "London"; return
        }
        switch manager.authorizationStatus {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways: manager.requestLocation()
        default: Task { await fetch(lat: 40.71, lon: -74.0); place = "New York" }   // fallback so the app still works
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ m: CLLocationManager) {
        Task { @MainActor in if m.authorizationStatus == .authorizedWhenInUse || m.authorizationStatus == .authorizedAlways { m.requestLocation() } }
    }
    nonisolated func locationManager(_ m: CLLocationManager, didUpdateLocations locs: [CLLocation]) {
        guard let l = locs.last else { return }
        Task { @MainActor in
            await fetch(lat: l.coordinate.latitude, lon: l.coordinate.longitude)
            let geo = CLGeocoder()
            if let p = try? await geo.reverseGeocodeLocation(l).first { place = p.locality ?? p.administrativeArea ?? "" }
        }
    }
    nonisolated func locationManager(_ m: CLLocationManager, didFailWithError e: Error) {
        Task { @MainActor in if weather == nil { await fetch(lat: 40.71, lon: -74.0); place = "New York" } }
    }

    private func fetch(lat: Double, lon: Double) async {
        guard !fetched || weather == nil else { return }
        let url = URL(string: "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&current=temperature_2m,weather_code")!
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let j = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let cur = j["current"] as? [String: Any],
              let t = cur["temperature_2m"] as? Double else { return }
        let code = (cur["weather_code"] as? Int) ?? 0
        fetched = true
        weather = Weather(tempC: t, code: code, summary: "\(Self.desc(code)) \(Int(t))°C")
    }

    static func desc(_ code: Int) -> String {
        switch code {
        case 0: return "Clear"; case 1,2: return "Partly cloudy"; case 3: return "Cloudy"
        case 45,48: return "Foggy"; case 51...67,80...82: return "Rainy"
        case 71...77,85,86: return "Snowy"; case 95...99: return "Stormy"; default: return "Mild"
        }
    }
}
