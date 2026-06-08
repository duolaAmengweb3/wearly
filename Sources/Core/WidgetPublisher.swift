import Foundation
import WidgetKit

enum WidgetPublisher {
    /// Light publish on any data change — keeps weather/outfit, refreshes closet count.
    @MainActor static func publish(store: Store) {
        var w = WidgetBridge.read()
        w.closetCount = store.closet.count
        write(w)
    }
    /// Rich publish from Today when an outfit is generated.
    static func publishToday(weather: Weather?, occasion: Occasion, itemNames: [String], closetCount: Int) {
        let w = WidgetData(weatherSummary: weather?.summary ?? "",
                           weatherSymbol: weather?.symbol ?? "tshirt",
                           occasion: occasion.label, itemNames: itemNames, closetCount: closetCount)
        write(w)
    }
    private static func write(_ w: WidgetData) {
        if let d = try? JSONEncoder().encode(w) { UserDefaults(suiteName: WidgetBridge.appGroup)?.set(d, forKey: WidgetBridge.key) }
        WidgetCenter.shared.reloadAllTimelines()
    }
}
