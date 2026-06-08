import WidgetKit
import SwiftUI

private let canvas = Color(red: 0.953, green: 0.941, blue: 0.914)   // paper
private let ink = Color(red: 0.106, green: 0.098, blue: 0.086)      // charcoal
private let mid = Color(red: 0.459, green: 0.431, blue: 0.396)
private let accent = Color(red: 0.722, green: 0.361, blue: 0.267)   // clay
private let sage = Color(red: 0.478, green: 0.545, blue: 0.435)

struct Entry: TimelineEntry { let date: Date; let data: WidgetData }

struct Provider: TimelineProvider {
    func placeholder(in c: Context) -> Entry { Entry(date: Date(), data: .empty) }
    func getSnapshot(in c: Context, completion: @escaping (Entry) -> Void) { completion(Entry(date: Date(), data: WidgetBridge.read())) }
    func getTimeline(in c: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        completion(Timeline(entries: [Entry(date: Date(), data: WidgetBridge.read())], policy: .after(Date().addingTimeInterval(3600))))
    }
}

struct WearlyWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: Entry
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text("TODAY").font(.system(size: 10, weight: .bold)).tracking(1.2).foregroundStyle(accent)
                Spacer()
                if !entry.data.weatherSummary.isEmpty {
                    HStack(spacing: 3) { Image(systemName: entry.data.weatherSymbol).font(.system(size: 10)); Text(entry.data.weatherSummary).font(.system(size: 10, weight: .medium)) }.foregroundStyle(sage)
                }
            }
            if entry.data.itemNames.isEmpty {
                Spacer()
                Text(entry.data.closetCount > 0 ? "Open Wearly for today's outfit" : "Add clothes to get started").font(.system(size: 13, weight: .medium)).foregroundStyle(mid)
                Spacer()
            } else {
                Text(entry.data.occasion.isEmpty ? "What to wear" : entry.data.occasion).font(.system(size: 13, weight: .semibold, design: .rounded)).foregroundStyle(ink)
                VStack(alignment: .leading, spacing: 3) {
                    ForEach(entry.data.itemNames.prefix(family == .systemSmall ? 3 : 4), id: \.self) { n in
                        HStack(spacing: 5) { Circle().fill(accent).frame(width: 4, height: 4); Text(n).font(.system(size: 12)).foregroundStyle(ink).lineLimit(1) }
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(14).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(canvas, for: .widget)
    }
}

@main
struct WearlyWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "WearlyWidget", provider: Provider()) { WearlyWidgetView(entry: $0) }
            .configurationDisplayName("Today's outfit")
            .description("Your weather and what to wear today.")
            .supportedFamilies([.systemSmall, .systemMedium])
    }
}
