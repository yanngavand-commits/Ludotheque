import SwiftUI

struct ContentView: View {
    @Environment(GameStore.self) private var store

    var body: some View {
        NavigationStack {
            List(store.games) { game in
                Text(game.name)
            }
            .navigationTitle("\(store.games.count) jeux")
            .overlay {
                if store.games.isEmpty {
                    if let message = store.errorMessage {
                        ContentUnavailableView(message, systemImage: "wifi.slash")
                    } else {
                        ProgressView()
                    }
                }
            }
            .task { await store.load() }
            .refreshable { await store.load() }
        }
    }
}

#Preview {
    ContentView().environment(GameStore())
}
