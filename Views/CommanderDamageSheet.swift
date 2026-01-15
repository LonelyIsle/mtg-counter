//
//  CommanderDamageSheet.swift
//  MTG Counter
//
//  Created by William Stewart on 1/4/26.
//

import SwiftUI

struct CommanderDamageSheet: View {
    @EnvironmentObject var store: GameStore
    let target: Player

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.players.filter { $0.id != target.id }) { source in
                    let val = (store.commanderDamage[target.id] ?? [:])[source.id] ?? 0

                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(source.name).font(.headline)
                            Text(val >= 21 ? "\(val) (21+)" : "\(val)")
                                .font(.subheadline)
                                .foregroundStyle(val >= 21 ? .red : .secondary)
                        }

                        Spacer()

                        HoldRepeatButton(title: "-") {
                            store.incCommanderDamage(targetId: target.id, sourceId: source.id, delta: -1)
                        }
                        HoldRepeatButton(title: "+") {
                            store.incCommanderDamage(targetId: target.id, sourceId: source.id, delta: 1)
                        }
                        HoldRepeatButton(title: "+5", onTap: {
                            store.incCommanderDamage(targetId: target.id, sourceId: source.id, delta: 5)
                        }, repeatInterval: 0.14, initialDelay: 0.35)
                        .frame(minWidth: 60)
                    }
                    .padding(.vertical, 6)
                }

                Button(role: .destructive) {
                    store.clearCommanderDamage(for: target.id)
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                } label: {
                    Text("Reset commander damage for \(target.name)")
                }
            }
            .navigationTitle("Commander: \(target.name)")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

