import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var pro: ProStore
    @State private var showPaywall = false
    @AppStorage("wearly.morningReminder") private var morningReminder = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Button { if !store.isPro { showPaywall = true } } label: {
                        HStack(spacing: 14) {
                            Image(systemName: store.isPro ? "checkmark.seal.fill" : "sparkles").font(.system(size: 20)).foregroundStyle(Theme.accent).frame(width: 30)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(store.isPro ? "Wearly Pro" : "Unlock Wearly Pro").font(.system(size: 16, weight: .semibold)).foregroundStyle(Theme.textHi)
                                Text(store.isPro ? "Thank you — unlocked forever" : "Unlimited daily styling · one-time").font(.system(size: 13)).foregroundStyle(Theme.textMid)
                            }
                            Spacer()
                            if !store.isPro { Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.textLow) }
                        }.card(padding: 16)
                    }.buttonStyle(.plain)

                    // style prefs (improves styling accuracy)
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Your style")
                        Text("Tell Wearly your body type, sizes or anything to keep in mind.").font(.system(size: 13)).foregroundStyle(Theme.textMid)
                        TextField("e.g. petite, size 8, prefer loose fits", text: Binding(get: { store.prefs.bodyNote }, set: { store.prefs.bodyNote = $0 }), axis: .vertical)
                            .font(.system(size: 15)).padding(10).background(Theme.canvas, in: RoundedRectangle(cornerRadius: 10)).frame(minHeight: 50)
                    }.frame(maxWidth: .infinity, alignment: .leading).card(padding: 16)

                    Toggle(isOn: Binding(get: { morningReminder }, set: { on in
                        morningReminder = on
                        if on { Task { if await NotificationService.requestAuth() { NotificationService.scheduleMorning() } else { morningReminder = false } } }
                        else { NotificationService.cancelMorning() }
                    })) {
                        HStack(spacing: 12) { Image(systemName: "sun.max").font(.system(size: 15)).foregroundStyle(Theme.accent).frame(width: 26)
                            VStack(alignment: .leading, spacing: 1) { Text("Morning reminder").font(.system(size: 15)).foregroundStyle(Theme.textHi); Text("A nudge at 7:30 with today's outfit").font(.system(size: 12)).foregroundStyle(Theme.textLow) } }
                    }.tint(Theme.accent).card(padding: 14)

                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Our promise")
                        promise("checkmark.shield", "Build your closet free, forever.")
                        promise("dollarsign.circle", "Pro is a one-time purchase. No subscription, no surprise charges.")
                        promise("lock", "Your closet stays private — on your device and your own iCloud.")
                    }.frame(maxWidth: .infinity, alignment: .leading).card(padding: 18)

                    VStack(spacing: 0) {
                        link("Rate Wearly", "star")
                        Divider().overlay(Theme.hairline)
                        link("Contact support", "envelope")
                        Divider().overlay(Theme.hairline)
                        Link(destination: URL(string: "https://duolaamengweb3.github.io/wearly/privacy.html")!) { row("Privacy policy", "hand.raised") }
                    }.card(padding: 4)
                    Text("Wearly 1.0").font(.caption2).foregroundStyle(Theme.textLow)
                }.padding(16)
            }
            .screenBackground().navigationTitle("Settings").toolbarBackground(Theme.canvas, for: .navigationBar)
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }
    private func promise(_ icon: String, _ t: String) -> some View {
        HStack(alignment: .top, spacing: 12) { Image(systemName: icon).font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.accent).frame(width: 24); Text(t).font(.system(size: 14)).foregroundStyle(Theme.textMid).lineSpacing(2); Spacer() }
    }
    private func link(_ t: String, _ icon: String) -> some View { Button { } label: { row(t, icon) }.buttonStyle(.plain) }
    private func row(_ t: String, _ icon: String) -> some View {
        HStack(spacing: 12) { Image(systemName: icon).font(.system(size: 15)).foregroundStyle(Theme.textMid).frame(width: 26); Text(t).font(.system(size: 15)).foregroundStyle(Theme.textHi); Spacer(); Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.textLow) }
            .padding(.horizontal, 12).padding(.vertical, 14).contentShape(Rectangle())
    }
}
