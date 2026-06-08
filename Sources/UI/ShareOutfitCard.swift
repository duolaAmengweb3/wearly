import SwiftUI

/// Shareable outfit card — Pro perk 4.3.2 (free distribution channel).
struct ShareOutfitCard: View {
    let garments: [Garment]
    let weatherSummary: String
    let occasion: String
    @Environment(\.dismiss) private var dismiss

    private var card: some View {
        VStack(spacing: 14) {
            HStack {
                Text("WEARLY").font(.system(size: 12, weight: .bold)).tracking(2).foregroundStyle(Theme.accent)
                Spacer()
                if !weatherSummary.isEmpty { Text(weatherSummary).font(.system(size: 12, weight: .medium)).foregroundStyle(Theme.sage) }
            }
            Text(occasion.isEmpty ? "Today's outfit" : occasion).font(.system(size: 22, weight: .bold, design: .rounded)).foregroundStyle(Theme.textHi).frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 8) {
                ForEach(garments) { g in GarmentThumb(garment: g, height: 130).frame(width: 96) }
            }
        }
        .padding(22).frame(width: 330)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(Theme.hairline, lineWidth: 1))
    }

    @MainActor private func rendered() -> Image {
        let r = ImageRenderer(content: card.padding(20).background(Theme.canvas))
        r.scale = 3
        return r.uiImage.map { Image(uiImage: $0) } ?? Image(systemName: "photo")
    }

    var body: some View {
        VStack(spacing: 18) {
            Capsule().fill(Theme.hairline).frame(width: 36, height: 5).padding(.top, 8)
            ScrollView { card.padding(.vertical, 8) }
            ShareLink(item: rendered(), preview: SharePreview("My outfit", image: rendered())) {
                Label("Share this look", systemImage: "square.and.arrow.up").fontWeight(.semibold)
            }.buttonStyle(PrimaryButtonStyle()).padding(.horizontal, 20).padding(.bottom, 16)
        }.screenBackground()
    }
}
