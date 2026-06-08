import SwiftUI

struct ClosetView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var pro: ProStore
    @State private var showAdd = false
    @State private var showInsights = false
    @State private var showPack = false
    @State private var showPaywall = false
    @State private var filter: Category?
    private let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    private var shown: [Garment] { filter == nil ? store.closet : store.closet.filter { $0.category == filter } }

    var body: some View {
        NavigationStack {
            ScrollView {
                if store.closet.isEmpty { empty }
                else {
                    VStack(spacing: 14) {
                        HStack(spacing: 10) {
                            toolButton("Insights", "chart.bar.doc.horizontal") { pro.isPro ? (showInsights = true) : (showPaywall = true) }
                            toolButton("Pack a trip", "suitcase") { pro.isPro ? (showPack = true) : (showPaywall = true) }
                        }
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                chip("All", nil)
                                ForEach(Category.allCases, id: \.self) { c in chip(c.label, c) }
                            }
                        }
                        LazyVGrid(columns: cols, spacing: 12) {
                            ForEach(shown) { g in
                                NavigationLink { GarmentDetailView(garment: g) } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        GarmentThumb(garment: g, height: 140)
                                        Text(g.name).font(.system(size: 13, weight: .medium)).foregroundStyle(Theme.textHi).lineLimit(1)
                                        Text("\(g.category.label) · warmth \(g.warmth)").font(.system(size: 11)).foregroundStyle(Theme.textLow)
                                    }.card(padding: 10)
                                }.buttonStyle(.plain)
                            }
                        }
                    }.padding(16)
                }
            }
            .screenBackground().navigationTitle("Closet").toolbarBackground(Theme.canvas, for: .navigationBar)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { showAdd = true } label: { Image(systemName: "plus") } } }
        }
        .sheet(isPresented: $showAdd) { AddGarmentFlow() }
        .sheet(isPresented: $showInsights) { ClosetInsightsView() }
        .sheet(isPresented: $showPack) { TripPackView() }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }
    private func toolButton(_ title: String, _ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 13)); Text(title).font(.system(size: 13, weight: .semibold))
                if !pro.isPro { Image(systemName: "lock.fill").font(.system(size: 9)) }
            }.foregroundStyle(Theme.accent).frame(maxWidth: .infinity).frame(height: 40).background(Theme.accentSoft, in: RoundedRectangle(cornerRadius: 12))
        }.buttonStyle(.plain)
    }
    private func chip(_ label: String, _ c: Category?) -> some View {
        Button { filter = c } label: {
            Text(label).font(.system(size: 13, weight: .medium)).foregroundStyle(filter == c ? .white : Theme.textMid)
                .padding(.horizontal, 12).padding(.vertical, 7)
                .background(filter == c ? Theme.accent : Theme.surface, in: Capsule())
                .overlay(Capsule().strokeBorder(Theme.hairline, lineWidth: filter == c ? 0 : 1))
        }.buttonStyle(.plain)
    }
    private var empty: some View {
        VStack(spacing: 14) {
            Spacer(minLength: 80)
            ZStack { Circle().fill(Theme.accentSoft).frame(width: 110, height: 110); Image(systemName: "square.grid.2x2").font(.system(size: 40)).foregroundStyle(Theme.accent) }
            Text("Your closet is empty").font(.system(size: 20, weight: .bold)).foregroundStyle(Theme.textHi)
            Text("Snap your clothes to add them. Wearly tags each piece automatically.").font(.subheadline).foregroundStyle(Theme.textMid).multilineTextAlignment(.center).padding(.horizontal, 32)
            Button { showAdd = true } label: { Label("Add clothes", systemImage: "camera") }.buttonStyle(PrimaryButtonStyle()).padding(.horizontal, 40).padding(.top, 4)
        }
    }
}

struct GarmentDetailView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State var garment: Garment
    @State private var confirmDelete = false
    @State private var priceText = ""
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                GarmentThumb(garment: garment, height: 240).card(padding: 12)
                VStack(spacing: 0) {
                    row("Name", garment.name)
                    Divider().overlay(Theme.hairline)
                    row("Category", garment.category.label)
                    Divider().overlay(Theme.hairline)
                    row("Color", garment.color.capitalized)
                    Divider().overlay(Theme.hairline)
                    row("Warmth", "\(garment.warmth)/5")
                    Divider().overlay(Theme.hairline)
                    row("Worn", "\(garment.wearCount) time\(garment.wearCount == 1 ? "" : "s")")
                    if let w = garment.lastWorn { Divider().overlay(Theme.hairline); row("Last worn", w.formatted(.dateTime.month().day())) }
                }.card(padding: 6)

                // cost-per-wear
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(title: "Cost per wear")
                    HStack {
                        Text("Price paid").font(.system(size: 14)).foregroundStyle(Theme.textMid); Spacer()
                        TextField("$0", text: $priceText).keyboardType(.decimalPad).multilineTextAlignment(.trailing).font(.system(size: 14, weight: .medium)).frame(width: 90)
                            .onChange(of: priceText) { _, v in garment.price = Double(v.filter { "0123456789.".contains($0) }); store.updateGarment(garment) }
                    }
                    if let cpw = garment.costPerWear {
                        Divider().overlay(Theme.hairline)
                        HStack { Text("Cost per wear").font(.system(size: 14)).foregroundStyle(Theme.textMid); Spacer(); Text(String(format: "$%.2f", cpw)).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.accent) }
                        Text("Wear it more to bring this down.").font(.system(size: 12)).foregroundStyle(Theme.textLow)
                    } else {
                        Text("Add what you paid to see your cost per wear.").font(.system(size: 12)).foregroundStyle(Theme.textLow)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading).card(padding: 16)
            }.padding(16)
        }
        .screenBackground().navigationTitle(garment.name).navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { Button(role: .destructive) { confirmDelete = true } label: { Image(systemName: "trash") }.tint(Theme.textMid) } }
        .confirmationDialog("Remove from closet?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Remove", role: .destructive) { store.deleteGarment(garment); dismiss() }
        }
        .onAppear { if let p = garment.price { priceText = String(format: "%g", p) } }
    }
    private func row(_ k: String, _ v: String) -> some View {
        HStack { Text(k).font(.system(size: 14)).foregroundStyle(Theme.textMid); Spacer(); Text(v).font(.system(size: 14, weight: .medium)).foregroundStyle(Theme.textHi) }.padding(.horizontal, 12).padding(.vertical, 13)
    }
}
