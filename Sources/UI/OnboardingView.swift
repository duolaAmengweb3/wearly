import SwiftUI

struct OnboardingView: View {
    var done: () -> Void
    @State private var page = 0
    private let pages: [(eyebrow: String, title: String, body: String, symbol: String)] = [
        ("01 — Your closet", "Everything you\nown, organized", "Snap your clothes once. Wearly recognizes each piece and keeps your whole wardrobe a tap away.", "tshirt"),
        ("02 — Every morning", "What to wear,\nsorted for today", "Real weather, your occasion, your body type — Wearly styles an outfit from clothes you already own.", "cloud.sun"),
        ("03 — Honest", "Yours to keep,\npay once", "No surprise charges, no weekly subscription. Build your closet free. Unlock styling with a single purchase.", "checkmark.seal")
    ]
    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $page) {
                ForEach(pages.indices, id: \.self) { i in
                    let p = pages[i]
                    VStack(alignment: .leading, spacing: 0) {
                        Spacer()
                        Image(systemName: p.symbol).font(.system(size: 40)).foregroundStyle(Theme.accent).padding(.bottom, 28)
                        Text(p.eyebrow).eyebrow().padding(.bottom, 12)
                        Text(p.title).font(Theme.serif(38)).foregroundStyle(Theme.textHi).lineSpacing(2).fixedSize(horizontal: false, vertical: true)
                        Text(p.body).font(.system(size: 16)).foregroundStyle(Theme.textMid).lineSpacing(5).padding(.top, 16).padding(.trailing, 24)
                        Spacer(); Spacer()
                    }.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 28).tag(i)
                }
            }.tabViewStyle(.page(indexDisplayMode: .always))
            VStack(spacing: 14) {
                Button(page < pages.count - 1 ? "Continue" : "Build my closet") {
                    if page < pages.count - 1 { withAnimation { page += 1 } } else { done() }
                }.buttonStyle(PrimaryButtonStyle())
                Text("Free to build · No account · Pay once for AI styling").font(.caption).foregroundStyle(Theme.textLow)
            }.padding(.horizontal, 24).padding(.bottom, 18)
        }
        .screenBackground()
    }
}
