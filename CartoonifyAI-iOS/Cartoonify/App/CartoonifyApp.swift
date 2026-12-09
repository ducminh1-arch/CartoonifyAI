import SwiftUI
import CartoonifyCore

@main
struct CartoonifyApp: App {
    var body: some Scene {
        WindowGroup {
            Text("Cartoonify AI — iOS Phase 1 (\(Styles.all.count) styles ready)")
                .padding()
                .preferredColorScheme(.dark)
        }
    }
}

