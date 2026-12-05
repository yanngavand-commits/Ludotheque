//
//  GameStore.swift
//  LudoMoissBatt
//
//  Created by Yann GAVAND on 05/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class GameStore {
    var games: [Game] = []
    var updated: Date?
    var isLoading = false
    var errorMessage: String?
    var categories: [String] = []
    // Identifiants des jeux favoris, enregistrés sur l'appareil
    var favorites: Set<Int> = Set(UserDefaults.standard.array(forKey: "favorites") as? [Int] ?? []) {
        didSet {
            UserDefaults.standard.set(Array(favorites), forKey: "favorites")
        }
    }

    func isFavorite(_ game: Game) -> Bool {
        favorites.contains(game.id)
    }

    func toggleFavorite(_ game: Game) {
        if favorites.contains(game.id) {
            favorites.remove(game.id)
        } else {
            favorites.insert(game.id)
        }
    }

    private let remoteURL = URL(string: "https://yanngavand-commits.github.io/Ludotheque/data.json")!
    private let cacheURL = URL.cachesDirectory.appending(path: "data.json")

    func load() async {
        // 1. Affichage immédiat depuis la copie locale, si elle existe
        if games.isEmpty, let cached = try? Data(contentsOf: cacheURL) {
            try? apply(cached)
        }

        // 2. Puis la version à jour sur GitHub
        isLoading = true
        defer { isLoading = false }
        do {
            var request = URLRequest(url: remoteURL)
            request.cachePolicy = .reloadIgnoringLocalCacheData
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
            try apply(data)
            try? data.write(to: cacheURL)
            errorMessage = nil
        } catch {
            if games.isEmpty {
                errorMessage = "La collection n'a pas pu être chargée."
            }
            print("Erreur de chargement :", error)
        }
    }

    private func apply(_ data: Data) throws {
        let catalog = try JSONDecoder().decode(Catalog.self, from: data)
        games = catalog.games.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        updated = catalog.updated
        categories = catalog.categories.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }
}
