import Foundation

/// Data shared app → widget via App Group.
struct WidgetData: Codable {
    var weatherSummary: String
    var weatherSymbol: String
    var occasion: String
    var itemNames: [String]      // today's outfit item names
    var closetCount: Int
    static let empty = WidgetData(weatherSummary: "", weatherSymbol: "tshirt", occasion: "", itemNames: [], closetCount: 0)
}

enum WidgetBridge {
    static let appGroup = "group.com.duolaameng.wearly"
    static let key = "wearly.widget.v1"
    static func read() -> WidgetData {
        guard let d = UserDefaults(suiteName: appGroup)?.data(forKey: key),
              let w = try? JSONDecoder().decode(WidgetData.self, from: d) else { return .empty }
        return w
    }
}
