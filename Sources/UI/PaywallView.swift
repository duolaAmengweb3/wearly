import SwiftUI

struct PaywallView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var pro: ProStore
    @Environment(\.dismiss) private var dismiss
    private let perks: [(String, String)] = [
        ("infinity", "Unlimited daily outfits — restyle anytime"),
        ("wand.and.stars", "Snap a full outfit → auto-add every piece"),
        ("suitcase", "Pack for any trip from your closet"),
        ("chart.bar.doc.horizontal", "Closet insights — see what you're missing"),
        ("square.and.arrow.up", "Share your looks as outfit cards")
    ]
    var body: some View {
        VStack(spacing: 0) {
            HStack { Spacer(); Button { dismiss() } label: { Image(systemName: "xmark").font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.textMid).padding(8) } }.padding(.horizontal, 12).padding(.top, 8)
            ScrollView {
                VStack(spacing: 22) {
                    VStack(spacing: 8) {
                        ZStack { Circle().fill(Theme.accentSoft).frame(width: 84, height: 84); Image(systemName: "sparkles").font(.system(size: 34)).foregroundStyle(Theme.accent) }
                        Text("Wearly Pro").font(.system(size: 26, weight: .bold)).foregroundStyle(Theme.textHi)
                        Text("Your stylist, every morning.").font(.subheadline).foregroundStyle(Theme.textMid)
                    }.padding(.top, 4)
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(perks, id: \.1) { p in
                            HStack(spacing: 12) { Image(systemName: p.0).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.accent).frame(width: 26); Text(p.1).font(.system(size: 15)).foregroundStyle(Theme.textHi); Spacer() }
                        }
                    }.card(padding: 18)
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "checkmark.shield.fill").font(.caption).foregroundStyle(Theme.success)
                        Text("Other stylist apps charge weekly or surprise you with recurring fees. Wearly: build your closet free, and Pro is a one-time purchase — no subscription, ever.")
                            .font(.system(size: 12)).foregroundStyle(Theme.textMid).lineSpacing(2)
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }.padding(16).padding(.bottom, 110)
            }
        }
        .screenBackground()
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                Button { Task { if await pro.purchase() { dismiss() } } } label: {
                    if pro.purchasing { ProgressView().tint(.white) } else { Text("Unlock Wearly Pro — \(pro.priceText) once") }
                }.buttonStyle(PrimaryButtonStyle()).disabled(pro.purchasing)
                HStack(spacing: 16) {
                    Button("Restore") { Task { await pro.restore(); if pro.isPro { dismiss() } } }
                    Link("Terms", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                    Link("Privacy", destination: URL(string: "https://duolaamengweb3.github.io/wearly/privacy.html")!)
                }.font(.caption).foregroundStyle(Theme.textLow)
            }.padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 8).background(Theme.canvas)
        }
    }
}
