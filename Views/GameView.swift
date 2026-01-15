import SwiftUI
import UIKit

struct GameView: View {
    @EnvironmentObject var store: GameStore
    @State private var showCustomLifePrompt = false
    @State private var customLifeInput = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    headerControls

                    ForEach(store.players) { p in
                        PlayerCardView(player: p)
                            .environmentObject(store)
                    }
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("MTG Counter")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("End Turn") {
                        store.clearAllMana()
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("New Game") {
                        store.newGame()
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                    }
                }
            }
        }
    }

    private var headerControls: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Players")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                Spacer()

                Menu {
                    ForEach(2...8, id: \.self) { c in
                        Button("\(c)") { store.setPlayerCount(c) }
                    }
                } label: {
                    Text("\(store.players.count)")
                        .font(.system(size: 14, weight: .bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(Color(.tertiarySystemFill))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }

            HStack {
                Text("Starting Life")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                Spacer()

                Picker("", selection: Binding(
                    get: {
                        switch store.startingLife {
                        case 20: return 20
                        case 30: return 30
                        case 40: return 40
                        default: return -1 // Custom
                        }
                    },
                    set: { newValue in
                        if newValue == -1 {
                            // Custom selected
                            customLifeInput = "\(store.startingLife)"
                            showCustomLifePrompt = true
                        } else {
                            store.startingLife = newValue
                            store.newGame()
                            store.save()
                        }
                    }
                )) {
                    Text("20").tag(20)
                    Text("30").tag(30)
                    Text("40").tag(40)
                    Text("Custom").tag(-1)
                }
                .pickerStyle(.segmented)
                .frame(width: 260)
            }
        }
        .alert("Custom Starting Life", isPresented: $showCustomLifePrompt) {
            TextField("Life total", text: $customLifeInput)
                .keyboardType(.numberPad)
            Button("Cancel", role: .cancel) { }
            Button("Set") {
                if let val = Int(customLifeInput), val > 0 {
                    store.startingLife = val
                    store.newGame()
                    store.save()
                }
            }
        } message: {
            Text("Enter a positive number")
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

