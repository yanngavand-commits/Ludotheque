//
//  Game.swift
//  LudoMoissBatt
//
//  Created by Yann GAVAND on 05/12/2026.
//

import Foundation

// Un jeu, tel que l'app l'utilisera partout
struct Game: Identifiable, Hashable {
    let id: Int
    let name: String
    let year: Int?
    let rating: Double?        // note moyenne BGG
    let weight: Double?        // complexité, de 1 à 5
    let isExpansion: Bool
    let minPlayers: Int?
    let maxPlayers: Int?
    let minPlaytime: Int?      // en minutes
    let maxPlaytime: Int?
    let minAge: Int?
    let categories: [String]
    let mechanics: [String]
    let summary: String
    let imageURL: URL?
}

// Le fichier data.json entier
struct Catalog: Decodable {
    let updated: Date?
    let categories: [String]
    let mechanics: [String]
    let games: [Game]

    // Les clés réelles du JSON sont u, C, M, R
    enum CodingKeys: String, CodingKey {
        case updated = "u", categories = "C", mechanics = "M", rows = "R"
    }

    init(from decoder: Decoder) throws {
        let box = try decoder.container(keyedBy: CodingKeys.self)
        let stamp = try box.decodeIfPresent(String.self, forKey: .updated)
        let cats = try box.decode([String].self, forKey: .categories)
        let mechs = try box.decode([String].self, forKey: .mechanics)
        let rows = try box.decode([Row].self, forKey: .rows)

        updated = stamp.flatMap { ISO8601DateFormatter().date(from: $0) }
        categories = cats
        mechanics = mechs
        games = rows.map { $0.game(categories: cats, mechanics: mechs) }
    }
}

// Une ligne brute de R : un tableau lu dans l'ordre, case par case
private struct Row: Decodable {
    let id: Int, name: String, year: Int
    let rating: Double?, weight: Double?
    let expansion: Int
    let minPlayers: Int?, maxPlayers: Int?
    let minPlaytime: Int?, maxPlaytime: Int?, minAge: Int?
    let categoryIndexes: [Int], mechanicIndexes: [Int]
    let summary: String, image: String

    init(from decoder: Decoder) throws {
        var row = try decoder.unkeyedContainer()
        id = try row.decode(Int.self)
        name = try row.decode(String.self)
        year = try row.decode(Int.self)
        rating = try row.decodeIfPresent(Double.self)
        weight = try row.decodeIfPresent(Double.self)
        expansion = try row.decode(Int.self)
        minPlayers = try row.decodeIfPresent(Int.self)
        maxPlayers = try row.decodeIfPresent(Int.self)
        minPlaytime = try row.decodeIfPresent(Int.self)
        maxPlaytime = try row.decodeIfPresent(Int.self)
        minAge = try row.decodeIfPresent(Int.self)
        categoryIndexes = try row.decode([Int].self)
        mechanicIndexes = try row.decode([Int].self)
        summary = try row.decode(String.self)
        image = try row.decode(String.self)
    }

    func game(categories: [String], mechanics: [String]) -> Game {
        Game(
            id: id, name: name,
            year: year == 0 ? nil : year,
            rating: rating, weight: weight,
            isExpansion: expansion == 1,
            minPlayers: minPlayers, maxPlayers: maxPlayers,
            minPlaytime: minPlaytime, maxPlaytime: maxPlaytime,
            minAge: minAge,
            categories: categoryIndexes.compactMap { categories.indices.contains($0) ? categories[$0] : nil },
            mechanics: mechanicIndexes.compactMap { mechanics.indices.contains($0) ? mechanics[$0] : nil },
            summary: summary,
            imageURL: image.isEmpty ? nil : URL(string: "https://cf.geekdo-images.com/" + image)
        )
    }
}
// Textes d'affichage, calculés à partir des données brutes
extension Game {
    var playersText: String? {
        guard let low = minPlayers, low > 0 else { return nil }
        guard let high = maxPlayers, high > low else { return "\(low) joueur" + (low > 1 ? "s" : "") }
        return "\(low) à \(high) joueurs"
    }

    var playtimeText: String? {
        guard let low = minPlaytime, low > 0 else { return nil }
        guard let high = maxPlaytime, high > low else { return "\(low) min" }
        return "\(low) à \(high) min"
    }

    var ratingText: String? {
        rating.map { $0.formatted(.number.precision(.fractionLength(1))) + " / 10" }
    }

    var weightText: String? {
        weight.map { $0.formatted(.number.precision(.fractionLength(1))) + " / 5" }
    }

    var ageText: String? {
        guard let age = minAge, age > 0 else { return nil }
        return "\(age) ans et +"
    }
}
