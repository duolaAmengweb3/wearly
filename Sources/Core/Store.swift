import SwiftUI

@MainActor
final class Store: ObservableObject {
    @Published var closet: [Garment] = []
    @Published var outfits: [Outfit] = []      // saved / planned outfits
    @Published var prefs = StylePrefs()
    @Published var isPro = false

    // daily AI rate-limit (anti-abuse + cost control; backend has no login so counted locally)
    @Published var genDate = ""
    @Published var genCount = 0
    @Published var cachedOutfit: Outfit?
    @Published var cachedDay = ""
    static let dailyFree = 1     // 1 free look/day = the hook; restyle / other occasions = Pro
    static let dailyPro = 15     // anti-abuse soft cap; effectively unlimited for humans

    private let key = "wearly.state.v2"
    private let kvs = NSUbiquitousKeyValueStore.default
    init() {
        load()
        NotificationCenter.default.addObserver(self, selector: #selector(iCloudChanged), name: NSUbiquitousKeyValueStore.didChangeExternallyNotification, object: kvs)
        kvs.synchronize(); mergeFromiCloud()
    }

    func garments(_ ids: [UUID]) -> [Garment] { ids.compactMap { id in closet.first { $0.id == id } } }

    // MARK: daily AI limit
    private func todayStr() -> String { let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; return f.string(from: Date()) }
    private func rollDay() {
        let t = todayStr()
        if genDate != t { genDate = t; genCount = 0 }
        if cachedDay != t { cachedOutfit = nil; cachedDay = t }
    }
    func dailyCap(_ isPro: Bool) -> Int { isPro ? Self.dailyPro : Self.dailyFree }
    func canGenerate(_ isPro: Bool) -> Bool { rollDay(); return genCount < dailyCap(isPro) }
    func generationsLeft(_ isPro: Bool) -> Int { rollDay(); return max(0, dailyCap(isPro) - genCount) }
    func recordGeneration() { rollDay(); genCount += 1; save() }
    func cacheOutfit(_ o: Outfit) { rollDay(); cachedOutfit = o; cachedDay = todayStr(); save() }
    func todaysCachedOutfit(for occasion: Occasion) -> Outfit? { rollDay(); if let c = cachedOutfit, c.occasion == occasion { return c }; return nil }

    func addGarment(_ g: Garment) { closet.insert(g, at: 0); save() }
    func updateGarment(_ g: Garment) { if let i = closet.firstIndex(where: { $0.id == g.id }) { closet[i] = g; save() } }
    func deleteGarment(_ g: Garment) { ImageStore.delete(g.imageName); closet.removeAll { $0.id == g.id }; save() }
    func markWorn(_ ids: [UUID]) {
        for i in closet.indices where ids.contains(closet[i].id) { closet[i].lastWorn = Date(); closet[i].wearCount += 1 }
        save()
    }
    func saveOutfit(_ o: Outfit) { var x = o; x.saved = true; outfits.insert(x, at: 0); save() }
    func deleteOutfit(_ o: Outfit) { outfits.removeAll { $0.id == o.id }; save() }

    /// Items not worn in 30+ days (cared-for closet nudge).
    var neglected: [Garment] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -30, to: Date())!
        return closet.filter { ($0.lastWorn ?? .distantPast) < cutoff }.prefix(6).map { $0 }
    }

    // MARK: persistence
    private struct Snapshot: Codable {
        var closet: [Garment]; var outfits: [Outfit]; var prefs: StylePrefs; var isPro: Bool
        var genDate: String? = nil; var genCount: Int? = nil; var cachedOutfit: Outfit? = nil; var cachedDay: String? = nil
    }
    private func save() {
        if let d = try? JSONEncoder().encode(Snapshot(closet: closet, outfits: outfits, prefs: prefs, isPro: isPro, genDate: genDate, genCount: genCount, cachedOutfit: cachedOutfit, cachedDay: cachedDay)) {
            UserDefaults.standard.set(d, forKey: key); kvs.set(d, forKey: key); kvs.synchronize()
        }
        WidgetPublisher.publish(store: self)
    }
    private func load() {
        guard let d = UserDefaults.standard.data(forKey: key), let s = try? JSONDecoder().decode(Snapshot.self, from: d) else {
            closet = Self.sampleCloset; return
        }
        closet = s.closet; outfits = s.outfits; prefs = s.prefs; isPro = s.isPro
        genDate = s.genDate ?? ""; genCount = s.genCount ?? 0; cachedOutfit = s.cachedOutfit; cachedDay = s.cachedDay ?? ""
    }
    @objc private func iCloudChanged() { Task { @MainActor in mergeFromiCloud() } }
    private func mergeFromiCloud() {
        guard let d = kvs.data(forKey: key), let s = try? JSONDecoder().decode(Snapshot.self, from: d) else { return }
        if s.closet.count >= closet.count { closet = s.closet; outfits = s.outfits }
        if s.isPro { isPro = true }
    }
}

extension Store {
    static let sampleCloset: [Garment] = [
        Garment(name: "White Tee", category: .top, color: "white", warmth: 1, seasons: ["spring","summer"], formality: "casual", imageName: "sample_tee"),
        Garment(name: "Gray Hoodie", category: .top, color: "gray", warmth: 4, seasons: ["fall","winter"], formality: "casual", imageName: "sample_hoodie"),
        Garment(name: "Blue Jeans", category: .bottom, color: "blue", warmth: 3, seasons: ["spring","summer","fall","winter"], formality: "casual", imageName: "sample_jeans"),
        Garment(name: "Chino Shorts", category: .bottom, color: "beige", warmth: 1, seasons: ["summer"], formality: "casual", imageName: "sample_shorts"),
        Garment(name: "Leather Jacket", category: .outerwear, color: "black", warmth: 3, seasons: ["spring","fall"], formality: "smart-casual", imageName: "sample_jacket"),
        Garment(name: "Red Sneakers", category: .shoes, color: "red", warmth: 2, seasons: ["spring","summer","fall"], formality: "casual", imageName: "sample_sneakers"),
        Garment(name: "White Shirt", category: .top, color: "white", warmth: 2, seasons: ["spring","summer","fall"], formality: "smart-casual", imageName: "sample_shirt"),
        Garment(name: "Loafers", category: .shoes, color: "brown", warmth: 2, seasons: ["spring","fall"], formality: "smart-casual", imageName: "sample_loafers")
    ]
}
