import SwiftUI

struct ContentView: View {
    @Environment(GameStore.self) private var store
    @State private var selection: Game.ID?
    @State private var searchText = ""

    // Les jeux à afficher : sans les extensions, filtrés par la recherche
    private var visibleGames: [Game] {
        let base = store.games.filter { !$0.isExpansion }
        guard !searchText.isEmpty else { return base }
        return base.filter { $0.name.localizedStandardContains(searchText) }
    }

    var body: some View {
        NavigationSplitView {
            List(visibleGames, selection: $selection) { game in
                GameRow(game: game)
            }
            .navigationTitle("Ludothèque")
            .searchable(text: $searchText, prompt: "Rechercher un jeu")
            .overlay {
                if store.games.isEmpty {
                    if let message = store.errorMessage {
                        ContentUnavailableView(message, systemImage: "wifi.slash")
                    } else {
                        ProgressView()
                    }
                } else if visibleGames.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                }
            }
            .task { await store.load() }
            .refreshable { await store.load() }
        } detail: {
            if let id = selection, let game = store.games.first(where: { $0.id == id }) {
                GameDetailView(game: game)
            } else {
                ContentUnavailableView("Choisis un jeu", systemImage: "dice")
            }
        }
    }
}

#Preview {
    ContentView().environment(GameStore())
}
