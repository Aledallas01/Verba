import SwiftUI
import SwiftData

@main
struct VerbaApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: Responsum.self)
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            Tab("Responde", systemImage: "sparkles") {
                ComposeView()
            }
            Tab("Cronologia", systemImage: "clock.arrow.circlepath") {
                HistoryView()
            }
        }
        .tint(Theme.gold)
        .tabBarMinimizeBehavior(.onScrollDown)
    }
}
