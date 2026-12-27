extension LLVM.Triple {
    static func isComponent(_ text: String) -> Bool {
        !text.isEmpty
            && text.utf8.allSatisfy { byte in
                (48...57).contains(byte) || (65...90).contains(byte) || (97...122).contains(byte)
                    || byte == 95 || byte == 46
            }
    }

    static func component(before separator: UInt8, from rest: inout Substring.UTF8View) -> Substring? {
        guard let end = rest.firstIndex(of: separator) else { return nil }
        let component = rest[..<end]
        rest = rest[rest.index(after: end)...]
        return Substring(component)
    }
}
