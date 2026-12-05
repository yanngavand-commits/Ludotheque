//
//  GameFilter.swift
//  LudoMoissBatt
//
//  Created by Yann GAVAND on 05/12/2026.
//

import Foundation

// Les choix de tri
enum GameSort: String, CaseIterable, Identifiable {
    case rating = "Note"
    case name = "Nom"
    case playtime = "Durée"
    case weight = "Complexité"
    case year = "Année"
    var id: Self { self }
}

// Les 4 niveaux de complexité, mêmes seuils que la page web
enum WeightClass: Int, CaseIterable, Identifiable {
    case light = 1, medium, heavy, expert
    var id: Self { self }

    var label: String {
        switch self {
        case .light: "Léger"
        case .medium: "Moyen"
        case .heavy: "Costaud"
        case .expert: "Expert"
        }
    }

    init?(_ weight: Double?) {
        guard let weight, weight > 0 else { return nil }
        switch weight {
        case ..<2: self = .light
        case ..<2.8: self = .medium
        case ..<3.6: self = .heavy
        default: self = .expert
        }
    }
}

struct GameFilter: Equatable {
    var players = 0                     // 0 = tous, 8 = 8 et plus
    var maxTime = 0                     // en minutes, 0 = peu importe
    var weight: WeightClass? = nil      // nil = toutes
    var categories: Set<String> = []    // vide = tous les thèmes
    var coopOnly = false
    var showExpansions = false
    var favoritesOnly = false
    var sort: GameSort = .rating

    static let timeChoices = [0, 20, 30, 45, 60, 90, 120]

    // Vrai si au moins un filtre est posé (le tri ne compte pas)
    var isActive: Bool {
        var copy = self
        copy.sort = .rating
        return copy != GameFilter()
    }

    func matches(_ game: Game) -> Bool {
        if !showExpansions && game.isExpansion { return false }
        if coopOnly && !game.mechanics.contains("Cooperative Game") { return false }

        if players > 0 {
            guard let low = game.minPlayers, low > 0 else { return false }
            let high = game.maxPlayers ?? low
            if players == 8 {
                if high < 8 { return false }
            } else if players < low || players > high {
                return false
            }
        }

        if maxTime > 0 {
            guard let time = game.shortestPlaytime, time <= maxTime else { return false }
        }

        if let weight, WeightClass(game.weight) != weight { return false }

        if !categories.isEmpty && categories.isDisjoint(with: game.categories) { return false }

        return true
    }

    func sorted(_ games: [Game]) -> [Game] {
        switch sort {
        case .rating:
            games.sorted { ($0.rating ?? 0) > ($1.rating ?? 0) }
        case .name:
            games.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        case .playtime:
            games.sorted { ($0.averagePlaytime ?? 999) < ($1.averagePlaytime ?? 999) }
        case .weight:
            games.sorted { ($0.weight ?? 9) < ($1.weight ?? 9) }
        case .year:
            games.sorted { ($0.year ?? 0) > ($1.year ?? 0) }
        }
    }
}

extension Game {
    var shortestPlaytime: Int? {
        [minPlaytime, maxPlaytime].compactMap { $0 }.first { $0 > 0 }
    }

    var averagePlaytime: Int? {
        let values = [minPlaytime, maxPlaytime].compactMap { $0 }.filter { $0 > 0 }
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / values.count
    }
}
