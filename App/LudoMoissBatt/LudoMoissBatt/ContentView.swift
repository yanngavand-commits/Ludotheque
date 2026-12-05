import SwiftUI

struct ContentView: View {
    @Environment(GameStore.self) private var store
    @State private var selection: Game.ID?
    @State private var searchText = ""
    @State private var filter = GameFilter()
    @State private var showFilters = false

    // Filtres, puis recherche, puis tri
    private var visibleGames: [Game] {
        let kept = store.games.filter { game in
            filter.matches(game)
            && (searchText.isEmpty || game.name.localizedStandardContains(searchText))
        }
        return filter.sorted(kept)
    }

    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                Section {
                    ForEach(visibleGames) { game in
                        GameRow(game: game)
                    }
                } header: {
                    if !store.games.isEmpty {
                        Text("\(visibleGames.count) jeux")
                    }
                }
            }
            .navigationTitle("Ludothèque")
            .searchable(text: $searchText, prompt: "Rechercher un jeu")
            .toolbar {
                ToolbarItem {
                    Button {
                        showFilters = true
                    } label: {
                        Label("Filtres", systemImage: filter.isActive
                              ? "line.3.horizontal.decrease.circle.fill"
                              : "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .sheet(isPresented: $showFilters) {
                FilterView(filter: $filter, allCategories: store.categories)
            }
            .overlay {
                if store.games.isEmpty {
                    if let message = store.errorMessage {
                        ContentUnavailableView(message, systemImage: "wifi.slash")
                    } else {
                        ProgressView()
                    }
                } else if visibleGames.isEmpty {
                    if searchText.isEmpty {
                        ContentUnavailableView("Aucun jeu ne correspond",
                                               systemImage: "line.3.horizontal.decrease.circle",
                                               description: Text("Modifie ou réinitialise les filtres."))
                    } else {
                        ContentUnavailableView.search(text: searchText)
                    }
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
