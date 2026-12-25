import Darwin
import SwiftUI

@main
struct ChestnutApp: App {
    @StateObject private var controller = EmulatorController()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let logURL = docs.appendingPathComponent("chestnut.log")
        freopen(logURL.path, "w", stderr)
        setvbuf(stderr, nil, _IONBF, 0)
        fputs("[ios] Chestnut started\n", stderr)
    }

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
