import SwiftUI

struct RootView: View {
    @State private var tab = ProcessInfo.processInfo.arguments.contains("-tabPlan") ? 2 :
                             (ProcessInfo.processInfo.arguments.contains("-tabCloset") ? 1 : 0)
    @State private var demoPaywall = ProcessInfo.processInfo.arguments.contains("-demoPaywall")
    @State private var demoAdd = ProcessInfo.processInfo.arguments.contains("-demoAdd")
    @State private var demoInsights = ProcessInfo.processInfo.arguments.contains("-demoInsights")
    @State private var demoPack = ProcessInfo.processInfo.arguments.contains("-demoPack")
    @State private var demoBuilder = ProcessInfo.processInfo.arguments.contains("-demoBuilder")
    var body: some View {
        TabView(selection: $tab) {
            TodayView().tabItem { Label("Today", systemImage: "sparkles") }.tag(0)
            ClosetView().tabItem { Label("Closet", systemImage: "square.grid.2x2") }.tag(1)
            PlannerView().tabItem { Label("Plan", systemImage: "calendar") }.tag(2)
            SettingsView().tabItem { Label("Settings", systemImage: "gearshape") }.tag(3)
        }
        .sheet(isPresented: $demoPaywall) { PaywallView() }
        .sheet(isPresented: $demoAdd) { AddGarmentFlow() }
        .sheet(isPresented: $demoInsights) { ClosetInsightsView() }
        .sheet(isPresented: $demoPack) { TripPackView() }
        .sheet(isPresented: $demoBuilder) { OutfitBuilderView() }
    }
}
