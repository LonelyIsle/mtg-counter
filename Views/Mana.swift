import Foundation

/// Represents the six common types of mana in Magic: The Gathering.
public enum ManaSymbol: String, CaseIterable, Codable, Hashable {
    /// White mana symbol.
    case white = "W"
    /// Blue mana symbol.
    case blue = "U"
    /// Black mana symbol.
    case black = "B"
    /// Red mana symbol.
    case red = "R"
    /// Green mana symbol.
    case green = "G"
    /// Colorless mana symbol.
    case colorless = "C"
}

/// Represents a collection of mana symbols and their respective counts.
public typealias ManaPool = [ManaSymbol: Int]

/// Represents a nested mapping of commander UUIDs to another mapping of UUIDs and integers.
public typealias CommanderMatrix = [UUID: [UUID: Int]]
