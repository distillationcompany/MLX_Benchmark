import SwiftUI

@main
struct MLXVLMWorkbenchApp: App {
    @StateObject private var controller = BenchmarkController()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(controller)
                .frame(minWidth: 1080, minHeight: 720)
        }
        .defaultSize(width: 1220, height: 800)
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
    }
}
