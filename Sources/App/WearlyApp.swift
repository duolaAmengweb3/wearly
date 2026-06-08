import SwiftUI

@main
struct WearlyApp: App {
    @StateObject private var store = Store()
    @StateObject private var pro = ProStore()
    @StateObject private var weather = WeatherService()
    @AppStorage("wearly.onboarded") private var onboarded = false

    var body: some Scene {
        WindowGroup {
            Group {
                if onboarded || ProcessInfo.processInfo.arguments.contains("-skipOnboard") {
                    RootView()
                } else {
                    OnboardingView { onboarded = true; weather.refresh() }
                }
            }
            .environmentObject(store)
            .environmentObject(pro)
            .environmentObject(weather)
            .preferredColorScheme(.light)
            .tint(Theme.accent)
            .task { await pro.load(); store.isPro = pro.isPro; weather.refresh() }
            .onChange(of: pro.isPro) { _, v in store.isPro = v }
        }
    }
}
