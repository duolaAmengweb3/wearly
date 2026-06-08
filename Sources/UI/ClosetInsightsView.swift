import SwiftUI

/// Closet gap analysis (4.3.4, Pro) — local heuristic, no purchases/affiliate (account-safe, advice only).
struct ClosetInsightsView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    struct Insight: Identifiable { let id = UUID(); let icon: String; let title: String; let detail: String; let good: Bool }

    private var insights: [Insight] {
        var out: [Insight] = []
        let c = store.closet
        func count(_ cat: Category) -> Int { c.filter { $0.category == cat }.count }
        // category coverage
        for cat in [Category.top, .bottom, .shoes] where count(cat) < 2 {
            out.append(Insight(icon: cat.symbol, title: "Thin on \(cat.label.lowercased())s", detail: "You have \(count(cat)). A couple more would unlock far more outfit combinations.", good: false))
        }
        if count(.outerwear) == 0 {
            out.append(Insight(icon: "coat", title: "No outerwear", detail: "Add a jacket or coat so Wearly can dress you for cold and wind.", good: false))
        }
        // weather coverage
        let light = c.filter { $0.warmth <= 2 && $0.category != .shoes }.count
        let warm = c.filter { $0.warmth >= 4 }.count
        if light < 2 { out.append(Insight(icon: "sun.max", title: "Few hot-weather pieces", detail: "Light tops/bottoms are limited — summer days will repeat fast.", good: false)) }
        if warm == 0 { out.append(Insight(icon: "snowflake", title: "Nothing warm", detail: "No warm layers for cold days. A sweater or warm coat would help.", good: false)) }
        // formality
        let formal = c.filter { $0.formality.contains("formal") }.count
        if formal == 0 { out.append(Insight(icon: "sparkles", title: "No dressier options", detail: "Everything is casual. One smart top or pair of shoes covers dates and events.", good: false)) }
        if out.isEmpty { out.append(Insight(icon: "checkmark.seal.fill", title: "Well-rounded closet", detail: "You've got solid coverage across categories, weather and occasions. Nice.", good: true)) }
        return out
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    HStack(spacing: 10) {
                        ZStack { Circle().fill(Theme.accentSoft).frame(width: 44, height: 44); Image(systemName: "chart.bar.doc.horizontal").foregroundStyle(Theme.accent) }
                        VStack(alignment: .leading, spacing: 2) { Text("\(store.closet.count) pieces").font(.system(size: 16, weight: .semibold)).foregroundStyle(Theme.textHi); Text("What your closet is missing").font(.system(size: 13)).foregroundStyle(Theme.textMid) }
                        Spacer()
                    }.frame(maxWidth: .infinity, alignment: .leading)

                    ForEach(insights) { i in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: i.icon).font(.system(size: 16)).foregroundStyle(i.good ? Theme.success : Theme.accent).frame(width: 28)
                            VStack(alignment: .leading, spacing: 3) { Text(i.title).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.textHi); Text(i.detail).font(.system(size: 13)).foregroundStyle(Theme.textMid).lineSpacing(2) }
                            Spacer()
                        }.card(padding: 14)
                    }
                    Text("Suggestions only — Wearly never sells clothes or takes you shopping.").font(.system(size: 11)).foregroundStyle(Theme.textLow).multilineTextAlignment(.center).padding(.top, 4)
                }.padding(16)
            }
            .screenBackground().navigationTitle("Closet insights").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { dismiss() } } }
        }
    }
}
