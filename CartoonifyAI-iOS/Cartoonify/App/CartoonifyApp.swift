import SwiftUI

@main
struct CartoonifyApp: App {
    @State private var showLaunchScreen: Bool = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                AppShellView()

                if showLaunchScreen {
                    LaunchScreenView()
                        .transition(.opacity)
                        .zIndex(100)
                }
            }
            .preferredColorScheme(.dark)
            .onAppear {
                guard showLaunchScreen else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    withAnimation(.easeOut(duration: 0.35)) {
                        showLaunchScreen = false
                    }
                }
            }
        }
    }
}
