import SwiftUI

struct GameRow: View {
    let game: Game
    var isFavorite = false

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: game.imageURL) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                Color.secondary.opacity(0.15)
            }
            .frame(width: 56, height: 56)
            .clipShape(.rect(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(game.name)
                    .font(.headline)
                    .lineLimit(2)
                HStack(spacing: 10) {
                    if let players = game.playersText {
                        Label(players, systemImage: "person.2")
                    }
                    if let time = game.playtimeText {
                        Label(time, systemImage: "clock")
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            if isFavorite {
                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)
            }
        }   // ← fin du HStack principal
        .padding(.vertical, 2)
    }
}
