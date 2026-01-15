import SwiftUI

@main
struct MTGCounterApp: App {
    @StateObject private var store = GameStore()

    var body: some Scene {
        WindowGroup {
            GameView()
                .environmentObject(store)
                .onAppear { store.load() }
        }
    }
}
