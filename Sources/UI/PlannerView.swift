import SwiftUI

struct PlannerView: View {
    @EnvironmentObject var store: Store
    @State private var showBuilder = false
    @State private var planDate: Date?

    private var week: [Date] { (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: Calendar.current.startOfDay(for: Date())) } }
    private func planned(_ day: Date) -> Outfit? { store.outfits.first { Calendar.current.isDate($0.date, inSameDayAs: day) && $0.date >= Calendar.current.startOfDay(for: Date()) } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    // week planner
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Plan your week")
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(week, id: \.self) { day in
                                    Button { planDate = day } label: { dayCard(day) }.buttonStyle(.plain)
                                }
                            }
                        }
                    }.frame(maxWidth: .infinity, alignment: .leading)

                    // saved outfits
                    VStack(alignment: .leading, spacing: 10) {
                        HStack { SectionHeader(title: "Saved outfits"); Spacer(); Button { showBuilder = true } label: { Label("Build", systemImage: "plus").font(.system(size: 13, weight: .medium)).foregroundStyle(Theme.accent) } }
                        if store.outfits.isEmpty {
                            Text("Save outfits from Today, or build your own.").font(.subheadline).foregroundStyle(Theme.textMid).padding(.vertical, 20)
                        } else {
                            ForEach(store.outfits) { o in
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        Label(o.occasion.label, systemImage: o.occasion.symbol).font(.system(size: 13, weight: .medium)).foregroundStyle(Theme.accent)
                                        Spacer()
                                        Button { store.deleteOutfit(o) } label: { Image(systemName: "trash").font(.system(size: 13)).foregroundStyle(Theme.textLow) }
                                    }
                                    OutfitStrip(garments: store.garments(o.garmentIDs), height: 110)
                                    if !o.weatherSummary.isEmpty { Text(o.weatherSummary).font(.system(size: 12)).foregroundStyle(Theme.textLow) }
                                }.card(padding: 14)
                            }
                        }
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }.padding(16)
            }
            .screenBackground().navigationTitle("Plan").toolbarBackground(Theme.canvas, for: .navigationBar)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { showBuilder = true } label: { Image(systemName: "plus") } } }
        }
        .sheet(isPresented: $showBuilder) { OutfitBuilderView() }
        .sheet(item: $planDate) { d in OutfitBuilderView(presetDate: d) }
    }

    private func dayCard(_ day: Date) -> some View {
        VStack(spacing: 6) {
            Text(day.formatted(.dateTime.weekday(.abbreviated))).font(.system(size: 12, weight: .semibold)).foregroundStyle(Calendar.current.isDateInToday(day) ? Theme.accent : Theme.textMid)
            Text(day.formatted(.dateTime.day())).font(.system(size: 15, weight: .bold)).foregroundStyle(Theme.textHi)
            if let o = planned(day) {
                GarmentThumb(garment: store.garments(o.garmentIDs).first ?? Garment(name: "", category: .top, imageName: ""), height: 64).frame(width: 64)
            } else {
                ZStack { RoundedRectangle(cornerRadius: 12).fill(Theme.canvas).frame(width: 64, height: 64); Image(systemName: "plus").foregroundStyle(Theme.textLow) }
            }
        }.frame(width: 80).card(padding: 10)
    }
}

extension Date: @retroactive Identifiable { public var id: TimeInterval { timeIntervalSince1970 } }
