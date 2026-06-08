import SwiftUI

/// Manual outfit builder (4.1.4) — pick a piece per slot, save / plan it.
struct OutfitBuilderView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    var presetDate: Date?
    @State private var picks: [Category: UUID] = [:]
    @State private var occasion: Occasion = .casual
    @State private var pickingSlot: Category?

    private let slots: [Category] = [.top, .bottom, .outerwear, .shoes]

    private var chosen: [Garment] { slots.compactMap { picks[$0] }.compactMap { id in store.closet.first { $0.id == id } } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) { ForEach(Occasion.allCases) { o in Button { occasion = o } label: { OccasionChip(occasion: o, selected: occasion == o) }.buttonStyle(.plain) } }
                    }
                    ForEach(slots, id: \.self) { slot in
                        Button { pickingSlot = slot } label: {
                            HStack(spacing: 12) {
                                if let id = picks[slot], let g = store.closet.first(where: { $0.id == id }) {
                                    GarmentThumb(garment: g, height: 64).frame(width: 64)
                                    VStack(alignment: .leading, spacing: 2) { Text(g.name).font(.system(size: 15, weight: .medium)).foregroundStyle(Theme.textHi); Text(slot.label).font(.system(size: 12)).foregroundStyle(Theme.textLow) }
                                } else {
                                    ZStack { RoundedRectangle(cornerRadius: 12).fill(Theme.canvas).frame(width: 64, height: 64); Image(systemName: slot.symbol).foregroundStyle(Theme.textLow) }
                                    Text("Add \(slot.label.lowercased())").font(.system(size: 15)).foregroundStyle(Theme.textMid)
                                }
                                Spacer(); Image(systemName: "chevron.right").font(.caption).foregroundStyle(Theme.textLow)
                            }.card(padding: 12)
                        }.buttonStyle(.plain)
                    }
                }.padding(16).padding(.bottom, 90)
            }
            .screenBackground().navigationTitle(presetDate == nil ? "Build an outfit" : "Plan outfit").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
            .safeAreaInset(edge: .bottom) {
                Button(presetDate == nil ? "Save outfit" : "Plan it") { save() }.buttonStyle(PrimaryButtonStyle()).disabled(chosen.count < 2).padding(.horizontal, 16).padding(.vertical, 10).background(Theme.canvas)
            }
            .sheet(item: $pickingSlot) { slot in SlotPicker(category: slot) { picks[slot] = $0; pickingSlot = nil } }
        }
    }
    private func save() {
        var o = Outfit(garmentIDs: chosen.map(\.id), occasion: occasion, why: "Built by you")
        if let d = presetDate { o.date = d }
        store.saveOutfit(o); dismiss()
    }
}

extension Category: Identifiable { var id: String { rawValue } }

struct SlotPicker: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    let category: Category
    var onPick: (UUID) -> Void
    private let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
    private var items: [Garment] { store.closet.filter { $0.category == category || (category == .bottom && $0.category == .dress) } }
    var body: some View {
        NavigationStack {
            ScrollView {
                if items.isEmpty { Text("No \(category.label.lowercased()) in your closet yet.").font(.subheadline).foregroundStyle(Theme.textMid).padding(40) }
                LazyVGrid(columns: cols, spacing: 12) {
                    ForEach(items) { g in
                        Button { onPick(g.id) } label: { VStack(spacing: 4) { GarmentThumb(garment: g, height: 90); Text(g.name).font(.system(size: 11)).foregroundStyle(Theme.textHi).lineLimit(1) }.card(padding: 6) }.buttonStyle(.plain)
                    }
                }.padding(16)
            }
            .screenBackground().navigationTitle("Pick a \(category.label.lowercased())").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
        }
    }
}
