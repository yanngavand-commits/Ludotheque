//
//  FilterView.swift
//  LudoMoissBatt
//
//  Created by Yann GAVAND on 05/12/2026.
//

import SwiftUI

struct FilterView: View {
    @Binding var filter: GameFilter
    let allCategories: [String]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Joueurs") {
                    Picker("Nombre de joueurs", selection: $filter.players) {
                        Text("Tous").tag(0)
                        ForEach(1...7, id: \.self) { count in
                            Text("\(count)").tag(count)
                        }
                        Text("8 +").tag(8)
                    }
                }

                Section("Durée") {
                    Picker("Durée maximale", selection: $filter.maxTime) {
                        ForEach(GameFilter.timeChoices, id: \.self) { minutes in
                            Text(minutes == 0 ? "Peu importe" : "\(minutes) min").tag(minutes)
                        }
                    }
                }

                Section("Complexité") {
                    Picker("Complexité", selection: $filter.weight) {
                        Text("Toutes").tag(WeightClass?.none)
                        ForEach(WeightClass.allCases) { level in
                            Text(level.label).tag(Optional(level))
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    Toggle("Coopératifs uniquement", isOn: $filter.coopOnly)
                    Toggle("Afficher les extensions", isOn: $filter.showExpansions)
                    Toggle("Favoris uniquement", isOn: $filter.favoritesOnly)
                    NavigationLink {
                        CategoryPicker(selection: $filter.categories, all: allCategories)
                    } label: {
                        LabeledContent("Thèmes",
                                       value: filter.categories.isEmpty ? "Tous" : "\(filter.categories.count) choisi(s)")
                    }
                }

                Section("Tri") {
                    Picker("Trier par", selection: $filter.sort) {
                        ForEach(GameSort.allCases) { order in
                            Text(order.rawValue).tag(order)
                        }
                    }
                }

                Section {
                    Button("Réinitialiser les filtres", role: .destructive) {
                        filter = GameFilter()
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle("Filtres")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK") { dismiss() }
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 420, minHeight: 520)
        #endif
    }
}

// Liste des thèmes à cocher
struct CategoryPicker: View {
    @Binding var selection: Set<String>
    let all: [String]

    var body: some View {
        List(all, id: \.self) { category in
            Button {
                if selection.contains(category) {
                    selection.remove(category)
                } else {
                    selection.insert(category)
                }
            } label: {
                HStack {
                    Text(category)
                        .foregroundStyle(.primary)
                    Spacer()
                    if selection.contains(category) {
                        Image(systemName: "checkmark")
                            .foregroundStyle(.tint)
                    }
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
        .navigationTitle("Thèmes")
    }
}
