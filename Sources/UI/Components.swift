import SwiftUI

struct SectionHeader: View {
    let title: String
    var body: some View { Text(title).eyebrow() }
}

/// Garment image. tile=true → clean light product tile (modern grid). tile=false → raw on canvas (editorial hero).
struct GarmentThumb: View {
    let garment: Garment
    var height: CGFloat = 120
    var tile: Bool = true
    var body: some View {
        Group {
            if let img = ImageStore.load(garment.imageName) {
                Image(uiImage: img).resizable().scaledToFit().padding(tile ? 6 : 0)
            } else {
                Image(systemName: garment.category.symbol).font(.system(size: height * 0.26)).foregroundStyle(Theme.textLow)
            }
        }
        .frame(maxWidth: .infinity).frame(height: height)
        .background(tile ? Theme.surface : .clear)
        .clipShape(RoundedRectangle(cornerRadius: tile ? 10 : 0, style: .continuous))
        .overlay { if tile { RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Theme.hairline, lineWidth: 1) } }
    }
}

/// Editorial occasion selector — text with an ink underline when active.
struct OccasionChip: View {
    let occasion: Occasion
    let selected: Bool
    var body: some View {
        VStack(spacing: 5) {
            Text(occasion.label).font(.system(size: 14, weight: selected ? .semibold : .regular)).foregroundStyle(selected ? Theme.textHi : Theme.textLow)
            Rectangle().fill(selected ? Theme.ink : .clear).frame(height: 1.5).frame(width: 22)
        }
    }
}

struct WeatherPill: View {
    let weather: Weather?
    let place: String
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: weather?.symbol ?? "location").font(.system(size: 12)).foregroundStyle(Theme.textMid)
            Text(weather.map { "\($0.summary)\(place.isEmpty ? "" : ", \(place)")" } ?? "Getting weather…")
                .font(.system(size: 13, weight: .medium)).foregroundStyle(Theme.textMid)
        }
    }
}

/// Outfit as large garment cut-outs on whitespace.
struct OutfitStrip: View {
    let garments: [Garment]
    var height: CGFloat = 168
    var body: some View {
        HStack(alignment: .center, spacing: 4) {
            if garments.isEmpty {
                Text("No items").font(.subheadline).foregroundStyle(Theme.textLow).frame(maxWidth: .infinity)
            } else {
                ForEach(garments) { g in GarmentThumb(garment: g, height: height).frame(maxWidth: .infinity) }
            }
        }
    }
}
