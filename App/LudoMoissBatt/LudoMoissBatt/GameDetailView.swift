//
//  GameDetailView.swift
//  LudoMoissBatt
//
//  Created by Yann GAVAND on 05/12/2026.
//

import SwiftUI

struct GameDetailView: View {
    let game: Game
    @Environment(GameStore.self) private var store

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                AsyncImage(url: game.imageURL) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    ProgressView()
                }
                .frame(maxWidth: .infinity, maxHeight: 300)

                VStack(alignment: .leading, spacing: 4) {
                    Text(game.name)
                        .font(.largeTitle.bold())
                    if let year = game.year {
                        Text(String(year))
                            .foregroundStyle(.secondary)
                    }
                }

                Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
                    infoRow("person.2", "Joueurs", game.playersText)
                    infoRow("clock", "Durée", game.playtimeText)
                    infoRow("figure.and.child.holdinghands", "Âge", game.ageText)
                    infoRow("star", "Note BGG", game.ratingText)
                    infoRow("brain", "Complexité", game.weightText)
                }

                if !game.summary.isEmpty {
                    Text(game.summary)
                }

                if !game.categories.isEmpty {
                    section("Thèmes", game.categories)
                }
                if !game.mechanics.isEmpty {
                    section("Mécaniques", game.mechanics)
                }
            }
            .padding()
            .frame(maxWidth: 700, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle(game.name)
        .toolbar {
            ToolbarItem {
                Button {
                    store.toggleFavorite(game)
                } label: {
                    Label(store.isFavorite(game) ? "Retirer des favoris" : "Ajouter aux favoris",
                          systemImage: store.isFavorite(game) ? "star.fill" : "star")
                }
            }
        }
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    // Une ligne « icône, libellé, valeur », absente si la valeur manque
    @ViewBuilder
    private func infoRow(_ icon: String, _ label: String, _ value: String?) -> some View {
        if let value {
            GridRow {
                Image(systemName: icon)
                    .foregroundStyle(.secondary)
                Text(label)
                    .foregroundStyle(.secondary)
                Text(value)
            }
        }
    }

    private func section(_ title: String, _ items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
            Text(items.joined(separator: " · "))
                .foregroundStyle(.secondary)
        }
    }
}
