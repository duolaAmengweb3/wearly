import SwiftUI

/// Trip packing (4.2.4, Pro) — a versatile capsule from your closet for a trip.
struct TripPackView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var destination = ""
    @State private var days = 4
    @State private var climate = "warm"
    @State private var result: (ids: [UUID], why: String, tip: String)?
    @State private var loading = false
    @State private var error: String?
    private let climates = ["hot", "warm", "mild", "cold", "mixed"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 0) {
                        HStack { Text("Destination").font(.system(size: 14)).foregroundStyle(Theme.textMid); Spacer(); TextField("Optional", text: $destination).multilineTextAlignment(.trailing).font(.system(size: 14, weight: .medium)) }.padding(.horizontal, 12).padding(.vertical, 13)
                        Divider().overlay(Theme.hairline)
                        HStack { Text("Days").font(.system(size: 14)).foregroundStyle(Theme.textMid); Spacer(); Stepper("\(days)", value: $days, in: 1...21).fixedSize().tint(Theme.accent) }.padding(.horizontal, 12).padding(.vertical, 6)
                    }.card(padding: 6)

                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Climate")
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) { ForEach(climates, id: \.self) { c in
                                Button { climate = c } label: { Text(c.capitalized).font(.system(size: 13, weight: .medium)).foregroundStyle(climate == c ? .white : Theme.textMid).padding(.horizontal, 13).padding(.vertical, 8).background(climate == c ? Theme.accent : Theme.surface, in: Capsule()).overlay(Capsule().strokeBorder(Theme.hairline, lineWidth: climate == c ? 0 : 1)) }.buttonStyle(.plain)
                            } }
                        }
                    }.frame(maxWidth: .infinity, alignment: .leading)

                    if loading { ProgressView().tint(Theme.accent).padding(20) }
                    else if let r = result {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: "Pack these \(r.ids.count) pieces")
                            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                                ForEach(store.garments(r.ids)) { g in VStack(spacing: 3) { GarmentThumb(garment: g, height: 80); Text(g.name).font(.system(size: 10)).foregroundStyle(Theme.textHi).lineLimit(1) } }
                            }
                            if !r.why.isEmpty { Text(r.why).font(.system(size: 13)).foregroundStyle(Theme.textMid).italic() }
                            if !r.tip.isEmpty { HStack(alignment: .top, spacing: 6) { Image(systemName: "lightbulb").font(.caption).foregroundStyle(Theme.sage); Text(r.tip).font(.system(size: 12)).foregroundStyle(Theme.textMid) } }
                        }.frame(maxWidth: .infinity, alignment: .leading).card(padding: 14)
                    }
                    if let e = error { Text(e).font(.footnote).foregroundStyle(Theme.warning) }
                }.padding(16).padding(.bottom, 90)
            }
            .screenBackground().navigationTitle("Pack for a trip").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { dismiss() } } }
            .safeAreaInset(edge: .bottom) {
                Button(result == nil ? "Pack my bag" : "Repack") { Task { await go() } }.buttonStyle(PrimaryButtonStyle()).disabled(loading || store.closet.isEmpty).padding(.horizontal, 16).padding(.vertical, 10).background(Theme.canvas)
            }
        }
    }
    private func go() async {
        loading = true; error = nil
        do { result = try await WearlyAPI.pack(closet: store.closet, days: days, climate: climate, destination: destination) }
        catch { self.error = (error as? APIError)?.errorDescription ?? "Couldn't pack. Try again." }
        loading = false
    }
}
