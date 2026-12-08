import SwiftUI

@main
struct MigaApp: App {
    @State private var store = MigaStore()

    var body: some Scene {
        WindowGroup {
            CasaView()
                .environment(store)
        }
    }
}
