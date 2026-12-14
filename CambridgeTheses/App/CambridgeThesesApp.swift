import SwiftUI

@main
struct CambridgeThesesApp: App {
    @StateObject private var library = LibraryStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(library)
                .environment(\.locale, Locale(identifier: "en_GB"))
                .tint(AppTheme.burgundy)
                .preferredColorScheme(.light)
        }
    }
}
