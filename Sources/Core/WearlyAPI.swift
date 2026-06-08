import UIKit

enum APIError: LocalizedError {
    case offline, server(String)
    var errorDescription: String? {
        switch self {
        case .offline: return "No connection. Wearly needs the internet to tag clothes and build outfits."
        case .server(let m): return m
        }
    }
}

/// Wearly Worker: garment recognition + weather-aware outfit generation.
enum WearlyAPI {
    static let base = URL(string: "https://wearly-api.hxu92521.workers.dev")!

    struct Tag: Decodable { var name: String; var category: String; var color: String?; var pattern: String?; var warmth: Int; var seasons: [String]?; var formality: String? }

    static func tag(_ image: UIImage) async throws -> Garment {
        let jpeg = (image.jpegData(compressionQuality: 0.7) ?? Data()).base64EncodedString()
        var req = URLRequest(url: base.appendingPathComponent("v1/tag"))
        req.httpMethod = "POST"; req.setValue("application/json", forHTTPHeaderField: "Content-Type"); req.timeoutInterval = 90
        req.httpBody = try JSONSerialization.data(withJSONObject: ["image": jpeg])
        let (data, resp) = try await send(req)
        guard (resp as? HTTPURLResponse)?.statusCode == 200 else { throw APIError.server(errMsg(data)) }
        let t = try JSONDecoder().decode(Tag.self, from: data)
        let cat = Category(rawValue: t.category) ?? .top
        return Garment(name: t.name.capitalized, category: cat, color: t.color ?? "", pattern: t.pattern ?? "solid",
                       warmth: t.warmth, seasons: t.seasons ?? [], formality: t.formality ?? "casual", imageName: UUID().uuidString)
    }

    struct OutfitResult: Decodable { var pick: [String]; var why: String; var excluded: [Excluded] }
    struct Excluded: Decodable { var id: String; var reason: String }

    static func outfit(closet: [Garment], weather: Weather?, occasion: Occasion, style: String = "") async throws -> Outfit {
        let items = closet.map { ["id": $0.id.uuidString, "name": $0.name, "category": $0.category.rawValue,
                                  "color": $0.color, "warmth": $0.warmth, "formality": $0.formality] as [String: Any] }
        let w = weather.map { "\(Int($0.tempC))°C, \($0.summary)" } ?? "mild"
        var req = URLRequest(url: base.appendingPathComponent("v1/outfit"))
        req.httpMethod = "POST"; req.setValue("application/json", forHTTPHeaderField: "Content-Type"); req.timeoutInterval = 90
        req.httpBody = try JSONSerialization.data(withJSONObject: ["closet": items, "weather": w, "occasion": occasion.rawValue, "style": style])
        let (data, resp) = try await send(req)
        guard (resp as? HTTPURLResponse)?.statusCode == 200 else { throw APIError.server(errMsg(data)) }
        let r = try JSONDecoder().decode(OutfitResult.self, from: data)
        let ids = r.pick.compactMap { UUID(uuidString: $0) }
        return Outfit(garmentIDs: ids, occasion: occasion, why: r.why, weatherSummary: w)
    }

    /// Snap an outfit (on a person or flat-lay) → multiple garments to add (Pro).
    struct BreakdownResult: Decodable { var items: [Tag] }
    static func breakdown(_ image: UIImage) async throws -> [Garment] {
        let jpeg = (image.jpegData(compressionQuality: 0.7) ?? Data()).base64EncodedString()
        var req = URLRequest(url: base.appendingPathComponent("v1/breakdown"))
        req.httpMethod = "POST"; req.setValue("application/json", forHTTPHeaderField: "Content-Type"); req.timeoutInterval = 90
        req.httpBody = try JSONSerialization.data(withJSONObject: ["image": jpeg])
        let (data, resp) = try await send(req)
        guard (resp as? HTTPURLResponse)?.statusCode == 200 else { throw APIError.server(errMsg(data)) }
        let r = try JSONDecoder().decode(BreakdownResult.self, from: data)
        return r.items.map { t in
            Garment(name: t.name.capitalized, category: Category(rawValue: t.category) ?? .top, color: t.color ?? "",
                    pattern: t.pattern ?? "solid", warmth: t.warmth, seasons: t.seasons ?? [], formality: t.formality ?? "casual", imageName: UUID().uuidString)
        }
    }

    struct PackResult: Decodable { var pack: [String]; var why: String; var tip: String }
    static func pack(closet: [Garment], days: Int, climate: String, destination: String) async throws -> (ids: [UUID], why: String, tip: String) {
        let items = closet.map { ["id": $0.id.uuidString, "name": $0.name, "category": $0.category.rawValue, "warmth": $0.warmth, "formality": $0.formality] as [String: Any] }
        var req = URLRequest(url: base.appendingPathComponent("v1/pack"))
        req.httpMethod = "POST"; req.setValue("application/json", forHTTPHeaderField: "Content-Type"); req.timeoutInterval = 90
        req.httpBody = try JSONSerialization.data(withJSONObject: ["closet": items, "days": days, "climate": climate, "destination": destination])
        let (data, resp) = try await send(req)
        guard (resp as? HTTPURLResponse)?.statusCode == 200 else { throw APIError.server(errMsg(data)) }
        let r = try JSONDecoder().decode(PackResult.self, from: data)
        return (r.pack.compactMap { UUID(uuidString: $0) }, r.why, r.tip)
    }

    private static func send(_ req: URLRequest) async throws -> (Data, URLResponse) {
        do { return try await URLSession.shared.data(for: req) } catch { throw APIError.offline }
    }
    private static func errMsg(_ d: Data) -> String {
        (try? JSONDecoder().decode([String: String].self, from: d))?["error"] ?? "Something went wrong. Try again."
    }
}
