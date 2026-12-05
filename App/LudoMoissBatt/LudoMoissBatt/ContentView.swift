import SwiftUI

struct ContentView: View {
    @Environment(GameStore.self) private var store
    @State private var selection: Game.ID?
    @State private var searchText = ""
    @State private var filter = GameFilter()
    @State private var showFilters = false
    @State private var scrollTarget: Game.ID?
    
    // Filtres, puis favoris, puis recherche, puis tri
    private var visibleGames: [Game] {
        let kept = store.games.filter { game in
            filter.matches(game)
            && (!filter.favoritesOnly || store.isFavorite(game))
            && (searchText.isEmpty || game.name.localizedStandardContains(searchText))
        }
        return filter.sorted(kept)
    }
    
    // Tire un jeu parmi ceux affichés, différent du jeu actuel si possible
    private func pickRandomGame() {
        var candidates = visibleGames
        if candidates.count > 1 {
            candidates.removeAll { $0.id == selection }
        }
        guard let game = candidates.randomElement() else { return }
        selection = game.id
        scrollTarget = game.id
    }
    private func favoriteButton(for game: Game) -> some View {
        Button {
            store.toggleFavorite(game)
        } label: {
            Label(store.isFavorite(game) ? "Retirer des favoris" : "Ajouter aux favoris",
                  systemImage: store.isFavorite(game) ? "star.slash" : "star")
        }
    }
    
    var body: some View {
        NavigationSplitView {
            ScrollViewReader { proxy in
                List(selection: $selection) {
                    Section {
                        ForEach(visibleGames) { game in
                            GameRow(game: game, isFavorite: store.isFavorite(game))
                                .swipeActions(edge: .leading) {
                                    favoriteButton(for: game)
                                        .tint(.yellow)
                                }
                                .contextMenu {
                                    favoriteButton(for: game)
                                }
                        }
                    } header: {
                        if !store.games.isEmpty {
                            Text("\(visibleGames.count) jeux")
                        }
                    }
                }
                .onChange(of: scrollTarget) { _, target in
                    guard let target else { return }
                    withAnimation {
                        proxy.scrollTo(target, anchor: .center)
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
                ToolbarItem {
                    Button {
                        pickRandomGame()
                    } label: {
                        Label("Au hasard", systemImage: "dice")
                    }
                    .disabled(visibleGames.isEmpty)
                    .keyboardShortcut("r", modifiers: .command)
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
