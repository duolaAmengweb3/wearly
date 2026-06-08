import SwiftUI

@MainActor
final class Store: ObservableObject {
    @Published var closet: [Garment] = []
    @Published var outfits: [Outfit] = []      // saved / planned outfits
    @Published var prefs = StylePrefs()
    @Published var isPro = false

    private let key = "wearly.state.v1"
    private let kvs = NSUbiquitousKeyValueStore.default
    init() {
        load()
        NotificationCenter.default.addObserver(self, selector: #selector(iCloudChanged), name: NSUbiquitousKeyValueStore.didChangeExternallyNotification, object: kvs)
        kvs.synchronize(); mergeFromiCloud()
    }

    func garments(_ ids: [UUID]) -> [Garment] { ids.compactMap { id in closet.first { $0.id == id } } }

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
    private struct Snapshot: Codable { var closet: [Garment]; var outfits: [Outfit]; var prefs: StylePrefs; var isPro: Bool }
    private func save() {
        if let d = try? JSONEncoder().encode(Snapshot(closet: closet, outfits: outfits, prefs: prefs, isPro: isPro)) {
            UserDefaults.standard.set(d, forKey: key); kvs.set(d, forKey: key); kvs.synchronize()
        }
        WidgetPublisher.publish(store: self)
    }
    private func load() {
        guard let d = UserDefaults.standard.data(forKey: key), let s = try? JSONDecoder().decode(Snapshot.self, from: d) else {
            closet = Self.sampleCloset; return
        }
        closet = s.closet; outfits = s.outfits; prefs = s.prefs; isPro = s.isPro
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
