/// Which photo sits in which of the two compare slots (0 = left, 1 = right).
public enum ComparePair {
    /// Puts `path` in `slot`. If it is already in the other slot, the two swap places,
    /// so the same photo is never on both sides.
    public static func placing(_ path: String, in slot: Int, of paths: [String]) -> [String] {
        guard paths.count == 2, paths.indices.contains(slot) else { return paths }
        var result = paths
        if result[1 - slot] == path { result[1 - slot] = result[slot] }
        result[slot] = path
        return result
    }
}
