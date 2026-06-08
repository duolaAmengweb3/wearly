import Foundation

enum Category: String, Codable, CaseIterable {
    case top, bottom, dress, outerwear, shoes, accessory
    var symbol: String {
        switch self {
        case .top: return "tshirt.fill"
        case .bottom: return "rectangle.portrait.fill"
        case .dress: return "figure.dress.line.vertical.figure"
        case .outerwear: return "coat"
        case .shoes: return "shoe.fill"
        case .accessory: return "bag.fill"
        }
    }
    var label: String { rawValue.capitalized }
}

enum Occasion: String, Codable, CaseIterable, Identifiable {
    case casual, work, date, sport, errand, formal
    var id: String { rawValue }
    var label: String {
        switch self {
        case .casual: return "Casual"; case .work: return "Work"; case .date: return "Date"
        case .sport: return "Sport"; case .errand: return "Errands"; case .formal: return "Formal"
        }
    }
    var symbol: String {
        switch self {
        case .casual: return "sun.max"; case .work: return "briefcase"; case .date: return "heart"
        case .sport: return "figure.run"; case .errand: return "cart"; case .formal: return "sparkles"
        }
    }
}

/// A garment in the closet. `imageName` points to a cut-out PNG saved in Documents.
struct Garment: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var category: Category
    var color: String = ""
    var pattern: String = "solid"
    var warmth: Int = 3          // 1 hot-only … 5 freezing
    var seasons: [String] = []
    var formality: String = "casual"
    var imageName: String        // file in Documents
    var addedAt = Date()
    var lastWorn: Date?
    var price: Double?           // optional, for cost-per-wear
    var wearCount: Int = 0
    var costPerWear: Double? { guard let p = price, p > 0 else { return nil }; return p / Double(max(1, wearCount)) }
}

/// A generated or saved outfit (references garment ids).
struct Outfit: Identifiable, Codable, Hashable {
    var id = UUID()
    var garmentIDs: [UUID]
    var occasion: Occasion = .casual
    var why: String = ""
    var date = Date()
    var saved = false
    var weatherSummary: String = ""
}

struct Weather: Codable, Hashable {
    var tempC: Double
    var code: Int          // WMO weather code
    var summary: String    // "Sunny 24°C"
    var isHot: Bool { tempC >= 26 }
    var isCold: Bool { tempC <= 10 }
    var symbol: String {
        switch code {
        case 0: return "sun.max.fill"
        case 1,2: return "cloud.sun.fill"
        case 3: return "cloud.fill"
        case 45,48: return "cloud.fog.fill"
        case 51...67, 80...82: return "cloud.rain.fill"
        case 71...77, 85,86: return "cloud.snow.fill"
        case 95...99: return "cloud.bolt.rain.fill"
        default: return "cloud.fill"
        }
    }
}

struct StylePrefs: Codable {
    var bodyNote: String = ""        // free text e.g. "petite, size 8"
    var avoidsFormal = false
    var homeCity: String = ""
}
