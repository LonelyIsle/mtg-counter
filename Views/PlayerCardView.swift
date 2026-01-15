import SwiftUI
import UIKit

struct PlayerCardView: View {
    @EnvironmentObject var store: GameStore
    let player: Player

    @State private var showCommander = false
    @State private var showDice = false
    @State private var lastRoll: (sides: Int, value: Int)?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // Header: color block + name + color picker + commander
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(player.color.uiColor.opacity(0.9))
                    .frame(width: 18, height: 18)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .stroke(Color(.sRGB, white: 1, opacity: 0.15), lineWidth: 1)
                    )

                TextField("Name", text: Binding(
                    get: { store.players.first(where: {$0.id == player.id})?.name ?? player.name },
                    set: { store.renamePlayer(player.id, $0) }
                ))
                .textFieldStyle(.roundedBorder)
                .font(.headline)

                Menu {
                    ForEach(PlayerColorChoice.allCases) { choice in
                        Button {
                            store.setPlayerColor(player.id, choice)
                            UISelectionFeedbackGenerator().selectionChanged()
                        } label: {
                            HStack {
                                Circle()
                                    .fill(choice.uiColor)
                                    .frame(width: 12, height: 12)
                                Text(choice.label)
                            }
                        }
                    }
                } label: {
                    Image(systemName: "paintpalette.fill")
                        .font(.system(size: 14, weight: .bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 10)
                        .background(Color(.tertiarySystemFill))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                Button {
                    showCommander = true
                } label: {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 16, weight: .bold))
                        .frame(width: 36, height: 36)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemFill))
                .foregroundStyle(.primary)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityLabel("Commander")

                Button("Dice") { showDice = true }
                    .font(.system(size: 14, weight: .bold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color(.secondarySystemFill))
                    .foregroundStyle(.primary)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            // Life row
            HStack {
                HoldRepeatButton(title: "-") { store.incLife(player.id, -1) }
                Spacer()

                Text("\(store.life[player.id, default: store.startingLife])")
                    .font(.system(size: 46, weight: .heavy, design: .rounded))
                    .monospacedDigit()

                Spacer()
                HoldRepeatButton(title: "+") { store.incLife(player.id, 1) }
            }

            // Mana row (tap +1, long press -1)
            HStack(spacing: 10) {
                ForEach(ManaSymbol.allCases, id: \.self) { sym in
                    let val = (store.mana[player.id] ?? [:])[sym] ?? 0

                    VStack(spacing: 4) {
                        Text(sym.rawValue)
                            .font(.system(size: 14, weight: .heavy))
                            .foregroundStyle(.secondary)

                        Text("\(val)")
                            .font(.system(size: 16, weight: .heavy))
                            .monospacedDigit()
                    }
                    .frame(width: 44, height: 44)
                    .background(Color(.tertiarySystemFill))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .onTapGesture {
                        store.incMana(player.id, sym, 1)
                        UISelectionFeedbackGenerator().selectionChanged()
                    }
                    .onLongPressGesture {
                        store.incMana(player.id, sym, -1)
                        UISelectionFeedbackGenerator().selectionChanged()
                    }
                }

                Spacer()

                Button("Clear") {
                    store.clearMana(player.id)
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                }
                .font(.system(size: 14, weight: .bold))
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemFill))
                .foregroundStyle(.primary)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            Text("Mana: tap +1, long-press -1")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(player.color.uiColor.opacity(0.18))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color(.sRGB, white: 1, opacity: 0.12), lineWidth: 1)
                )
        )
        .sheet(isPresented: $showCommander) {
            CommanderDamageSheet(target: player)
                .environmentObject(store)
        }
        .sheet(isPresented: $showDice) {
            DiceSheet(lastRoll: $lastRoll)
        }
    }
}
private struct DiceSheet: View {
    @Binding var lastRoll: (sides: Int, value: Int)?

    @Environment(\.dismiss) private var dismiss

    private let diceOptions: [Int] = [2, 4, 6, 8, 10, 12, 20]

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                if let last = lastRoll {
                    VStack(spacing: 8) {
                        Text("d\(last.sides)")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        Text("\(last.value)")
                            .font(.system(size: 56, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                    }
                    .padding()
                } else {
                    Text("Pick a die to roll")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                }

                // Dice grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 12) {
                    ForEach(diceOptions, id: \.self) { sides in
                        Button(action: { roll(sides) }) {
                            Text("d\(sides)")
                                .font(.system(size: 16, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color(.tertiarySystemFill))
                                .foregroundStyle(.primary)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                }
                .padding(.horizontal)

                if let last = lastRoll {
                    Button("Roll d\(last.sides) again") { roll(last.sides) }
                        .font(.system(size: 16, weight: .bold))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color(.secondarySystemFill))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .padding(.top, 4)
                }

                Spacer()
            }
            .padding(.top, 12)
            .navigationTitle("Dice Roller")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func roll(_ sides: Int) {
        let value = Int.random(in: 1...sides)
        lastRoll = (sides, value)
        UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
    }
}

