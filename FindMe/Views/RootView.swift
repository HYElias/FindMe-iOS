import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            NavigationStack { HomeView() }
                .tabItem { Label("홈", systemImage: "house") }
            NavigationStack { SavedItemsView() }
                .tabItem { Label("내 물건", systemImage: "square.stack") }
            NavigationStack { HistoryView() }
                .tabItem { Label("기록", systemImage: "clock.arrow.circlepath") }
            NavigationStack { PatternView() }
                .tabItem { Label("통계", systemImage: "chart.bar.xaxis") }
            NavigationStack { SettingsView() }
                .tabItem { Label("설정", systemImage: "gearshape") }
        }
        .tint(.blue)
    }
}
