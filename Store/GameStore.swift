import Foundation
import SwiftUI
import Combine

@MainActor
final class GameStore: ObservableObject {
    @Published var players: [Player] = (1...4).map { Player(name: "P\($0)", color: .gray) }
    @Published var startingLife: Int = 40

    @Published var life: [UUID: Int] = [:]
    @Published var mana: [UUID: ManaPool] = [:]
    @Published var commanderDamage: CommanderMatrix = [:]

    private let storageKey = "mtg_counter_store_v1"

    init() {
        rebuildState()
    }

    func setPlayerCount(_ count: Int) {
        let c = max(2, min(8, count))
        let existing = players

        players = (0..<c).map { i in
            if i < existing.count {
                return Player(name: existing[i].name, color: existing[i].color)
            } else {
                return Player(name: "P\(i+1)", color: .gray)
            }
        }

        rebuildState()
        save()
    }

    func renamePlayer(_ id: UUID, _ name: String) {
        guard let idx = players.firstIndex(where: { $0.id == id }) else { return }
        players[idx].name = name
        save()
    }

    func setPlayerColor(_ id: UUID, _ color: PlayerColorChoice) {
        guard let idx = players.firstIndex(where: { $0.id == id }) else { return }
        players[idx].color = color
        save()
    }

    func incLife(_ id: UUID, _ delta: Int) {
        life[id, default: startingLife] += delta
        save()
    }

    func incMana(_ id: UUID, _ symbol: ManaSymbol, _ delta: Int) {
        var pool = mana[id, default: defaultMana()]
        pool[symbol, default: 0] = max(0, (pool[symbol] ?? 0) + delta)
        mana[id] = pool
        save()
    }

    func clearMana(_ id: UUID) {
        mana[id] = defaultMana()
        save()
    }

    func clearAllMana() {
        for p in players {
            mana[p.id] = defaultMana()
        }
        save()
    }

    func incCommanderDamage(targetId: UUID, sourceId: UUID, delta: Int) {
        guard targetId != sourceId else { return }
        var row = commanderDamage[targetId, default: [:]]
        row[sourceId, default: 0] = max(0, row[sourceId, default: 0] + delta)
        commanderDamage[targetId] = row
        save()
    }

    func clearCommanderDamage(for targetId: UUID) {
        var row: [UUID: Int] = [:]
        for p in players where p.id != targetId { row[p.id] = 0 }
        commanderDamage[targetId] = row
        save()
    }

    func newGame() {
        rebuildState()
        save()
    }

    // MARK: Persistence
    func save() {
        do {
            let data = try JSONEncoder().encode(Snapshot(
                players: players,
                startingLife: startingLife,
                life: life,
                mana: mana,
                commanderDamage: commanderDamage
            ))
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch { }
    }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return }
        do {
            let snap = try JSONDecoder().decode(Snapshot.self, from: data)
            players = snap.players
            startingLife = snap.startingLife
            life = snap.life
            mana = snap.mana
            commanderDamage = snap.commanderDamage
            normalizeMatrices()
        } catch { }
    }

    // MARK: Helpers
    private func defaultMana() -> ManaPool {
        var m: ManaPool = [:]
        ManaSymbol.allCases.forEach { m[$0] = 0 }
        return m
    }

    private func rebuildState() {
        for p in players {
            life[p.id] = startingLife
            mana[p.id] = defaultMana()
        }

        commanderDamage = [:]
        for target in players {
            var row: [UUID: Int] = [:]
            for source in players where source.id != target.id {
                row[source.id] = 0
            }
            commanderDamage[target.id] = row
        }
    }

    private func normalizeMatrices() {
        for p in players {
            if life[p.id] == nil { life[p.id] = startingLife }
            if mana[p.id] == nil { mana[p.id] = defaultMana() }
        }

        let ids = Set(players.map(\.id))

        for target in players {
            var row = commanderDamage[target.id] ?? [:]
            for source in players where source.id != target.id {
                row[source.id] = row[source.id] ?? 0
            }
            row = row.filter { ids.contains($0.key) && $0.key != target.id }
            commanderDamage[target.id] = row
        }

        commanderDamage = commanderDamage.filter { ids.contains($0.key) }
    }

    private struct Snapshot: Codable {
        var players: [Player]
        var startingLife: Int
        var life: [UUID: Int]
        var mana: [UUID: ManaPool]
        var commanderDamage: CommanderMatrix
    }
}
