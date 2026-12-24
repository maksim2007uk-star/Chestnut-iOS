import SwiftUI

@main
struct ChestnutApp: App {
    @StateObject private var controller = EmulatorController()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView(controller: controller)
                .preferredColorScheme(.dark)
                .onChange(of: scenePhase) { newPhase in
                    controller.handleScenePhase(newPhase)
                }
        }
    }
}
