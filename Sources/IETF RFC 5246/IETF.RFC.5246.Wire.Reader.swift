internal import Binary
internal import IETF_RFC_9846

extension IETF.RFC.`5246`.Wire {
    struct Reader {
        private let bytes: [Byte]

        private(set) var index: Int

        init(_ bytes: [Byte]) {
            self.bytes = bytes
            self.index = 0
        }
    }
}

extension IETF.RFC.`5246`.Wire.Reader {
    var remaining: Int { bytes.count - index }

    var isAtEnd: Bool { index >= bytes.count }

    mutating func byte() throws(IETF.RFC.`5246`.Wire.Error) -> UInt8 {
        guard index < bytes.count else { throw .truncated }
        defer { index += 1 }
        return bytes[index].underlying
    }

    mutating func uint16() throws(IETF.RFC.`5246`.Wire.Error) -> UInt16 {
        let hi = try byte()
        let lo = try byte()
        return (UInt16(hi) << 8) | UInt16(lo)
    }

    mutating func uint24() throws(IETF.RFC.`5246`.Wire.Error) -> Int {
        var reader = IETF.RFC.`9846`.Wire.Reader(try take(3))
        do throws(IETF.RFC.`9846`.Wire.Error) {
            return Int(try reader.uint24())
        } catch {
            throw .truncated
        }
    }

    mutating func take(_ count: Int) throws(IETF.RFC.`5246`.Wire.Error) -> [Byte] {
        guard remaining >= count else { throw .truncated }
        let slice = bytes[index..<index + count]
        index += count
        return Array(slice)
    }

    mutating func vector8() throws(IETF.RFC.`5246`.Wire.Error) -> [Byte] {
        try take(Int(try byte()))
    }

    mutating func vector16() throws(IETF.RFC.`5246`.Wire.Error) -> [Byte] {
        try take(Int(try uint16()))
    }

    mutating func vector24() throws(IETF.RFC.`5246`.Wire.Error) -> [Byte] {
        try take(try uint24())
    }

    func expectEnd() throws(IETF.RFC.`5246`.Wire.Error) {
        guard isAtEnd else { throw .trailingData(remaining) }
    }
}
