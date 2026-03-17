import SwiftUI

@main
struct AmeathMacOSApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Settings {
            Text("Ameath Settings")
                .frame(width: 320, height: 160)
        }
    }
}
