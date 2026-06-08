import SwiftUI

struct TodayView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var pro: ProStore
    @EnvironmentObject var weather: WeatherService
    @State private var occasion: Occasion = .casual
    @State private var outfit: Outfit?
    @State private var generating = false
    @State private var error: String?
    @State private var showPaywall = false
    @State private var showAdd = false
    @State private var showShare = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // editorial masthead
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(Date().formatted(.dateTime.weekday(.wide).month().day())).eyebrow()
                            Text("What to wear").font(Theme.serif(34)).foregroundStyle(Theme.textHi)
                            WeatherPill(weather: weather.weather, place: weather.place).padding(.top, 3)
                        }
                        Spacer()
                        Button { showAdd = true } label: {
                            Image(systemName: "plus").font(.system(size: 16, weight: .medium)).foregroundStyle(Theme.textHi)
                                .frame(width: 42, height: 42).overlay(Circle().strokeBorder(Theme.hairline, lineWidth: 1))
                        }
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 20) {
                            ForEach(Occasion.allCases) { o in
                                Button { occasion = o; Task { await generate(reset: true) } } label: { OccasionChip(occasion: o, selected: occasion == o) }.buttonStyle(.plain)
                            }
                        }
                    }

                    if store.closet.isEmpty { emptyCloset }
                    else { hero }

                    if !store.neglected.isEmpty && !store.closet.isEmpty { neglected }
                }.padding(.horizontal, 20).padding(.top, 6).padding(.bottom, 24)
            }
            .screenBackground().navigationBarTitleDisplayMode(.inline).toolbarBackground(Theme.canvas, for: .navigationBar)
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .sheet(isPresented: $showAdd) { AddGarmentFlow() }
        .sheet(isPresented: $showShare) {
            if let o = outfit { ShareOutfitCard(garments: store.garments(o.garmentIDs), weatherSummary: weather.weather?.summary ?? "", occasion: occasion.label).presentationDetents([.large]) }
        }
        .task {
            if let cached = store.todaysCachedOutfit(for: occasion) { outfit = cached }
            else if outfit == nil, !store.closet.isEmpty { await generate(reset: true) }
        }
        .onChange(of: weather.weather) { _, _ in if outfit == nil, !store.closet.isEmpty { Task { await generate(reset: true) } } }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 18) {
            if generating {
                VStack(spacing: 12) { ProgressView().tint(Theme.ink); Text("Styling for \(weather.weather.map { "\(Int($0.tempC))°C" } ?? "today")…").font(.subheadline).foregroundStyle(Theme.textMid) }
                    .frame(maxWidth: .infinity).frame(height: 210)
            } else if let o = outfit {
                OutfitStrip(garments: store.garments(o.garmentIDs))
                    .padding(.vertical, 6)
                    .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
                if !o.why.isEmpty { Text(o.why).font(Theme.serif(17)).italic().foregroundStyle(Theme.textMid).lineSpacing(4) }
                HStack(spacing: 12) {
                    Button { store.markWorn(o.garmentIDs); publishWidget(o); haptic() } label: { Label("Wear this", systemImage: "checkmark") }.buttonStyle(PrimaryButtonStyle())
                    iconButton("heart") { store.saveOutfit(o); haptic() }
                    iconButton("square.and.arrow.up") { pro.isPro ? (showShare = true) : (showPaywall = true) }
                }
                if store.generationsLeft(pro.isPro) > 0 {
                    Button { regenerate() } label: {
                        Label("Show another option", systemImage: "arrow.triangle.2.circlepath").font(.system(size: 14, weight: .medium)).foregroundStyle(Theme.accent).frame(maxWidth: .infinity)
                    }.buttonStyle(.plain)
                } else if pro.isPro {
                    Text("You've styled a lot today — fresh looks reset tomorrow.").font(.system(size: 12)).foregroundStyle(Theme.textLow).frame(maxWidth: .infinity).multilineTextAlignment(.center)
                } else {
                    Button { showPaywall = true } label: {
                        Label("Unlock unlimited restyling", systemImage: "lock").font(.system(size: 14, weight: .medium)).foregroundStyle(Theme.accent).frame(maxWidth: .infinity)
                    }.buttonStyle(.plain)
                }
            } else if let e = error {
                VStack(spacing: 10) { Image(systemName: "exclamationmark.circle").foregroundStyle(Theme.warning); Text(e).font(.subheadline).foregroundStyle(Theme.textMid).multilineTextAlignment(.center) }.frame(maxWidth: .infinity).frame(height: 160)
                Button("Try again") { Task { await generate(reset: true) } }.buttonStyle(SecondaryButtonStyle())
            }
        }
    }

    private func iconButton(_ symbol: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { Image(systemName: symbol).font(.system(size: 17)).foregroundStyle(Theme.textHi).frame(width: 54, height: 54).overlay(Circle().strokeBorder(Theme.hairline, lineWidth: 1)) }.buttonStyle(.plain)
    }

    private var neglected: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Haven't worn lately")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) { ForEach(store.neglected) { g in GarmentThumb(garment: g, height: 92).frame(width: 80) } }
            }
        }
    }

    private var emptyCloset: some View {
        VStack(alignment: .center, spacing: 14) {
            Spacer(minLength: 50)
            Image(systemName: "tshirt").font(.system(size: 46)).foregroundStyle(Theme.textLow)
            Text("Let's build your closet").font(Theme.serif(22)).foregroundStyle(Theme.textHi)
            Text("Add a few clothes you own and Wearly will tell you what to wear today.").font(.subheadline).foregroundStyle(Theme.textMid).multilineTextAlignment(.center).padding(.horizontal, 24)
            Button { showAdd = true } label: { Label("Add clothes", systemImage: "camera") }.buttonStyle(PrimaryButtonStyle()).padding(.horizontal, 40).padding(.top, 6)
        }.frame(maxWidth: .infinity)
    }

    private func regenerate() {
        if !store.canGenerate(pro.isPro) { showPaywall = true; return }
        Task { await generate(reset: false) }
    }
    private func generate(reset: Bool) async {
        guard !store.closet.isEmpty else { return }
        // daily limit: free → paywall; Pro over the anti-abuse cap → keep current outfit, no call
        guard store.canGenerate(pro.isPro) else { if !pro.isPro { showPaywall = true }; return }
        generating = true; error = nil
        do {
            let o = try await WearlyAPI.outfit(closet: store.closet, weather: weather.weather, occasion: occasion, style: store.prefs.bodyNote)
            var x = o; x.occasion = occasion
            outfit = x
            store.recordGeneration(); store.cacheOutfit(x)
        } catch { self.error = (error as? APIError)?.errorDescription ?? error.localizedDescription }
        generating = false
    }
    private func publishWidget(_ o: Outfit) {
        WidgetPublisher.publishToday(weather: weather.weather, occasion: occasion, itemNames: store.garments(o.garmentIDs).map(\.name), closetCount: store.closet.count)
    }
    private func haptic() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}
