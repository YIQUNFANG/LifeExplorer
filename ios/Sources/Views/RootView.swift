import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("今日支线", systemImage: "sparkles") }
            CollectionView()
                .tabItem { Label("陈列盒", systemImage: "square.grid.2x2") }
            SettingsView()
                .tabItem { Label("设置", systemImage: "gearshape") }
        }
        .tint(.gold)
    }
}

struct ScreenBackground: View {
    var body: some View {
        RadialGradient(colors: [Color(hex: 0x26262B), .night], center: .top, startRadius: 0, endRadius: 700)
            .ignoresSafeArea()
    }
}
