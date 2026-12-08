import SwiftUI

@main
struct MigaWatchApp: App {
    @State private var store = MigaStore()

    var body: some Scene {
        WindowGroup {
            WatchCasaView()
                .environment(store)
        }
    }
}
