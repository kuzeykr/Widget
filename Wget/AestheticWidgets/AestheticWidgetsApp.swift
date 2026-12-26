import SwiftUI

@main
struct AestheticWidgetsApp: App {
    init() {
        AppStorageStore.registerDefaults()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
