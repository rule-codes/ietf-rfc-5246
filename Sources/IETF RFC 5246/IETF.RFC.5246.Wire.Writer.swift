internal import Binary

extension IETF.RFC.`5246`.Wire {
    static func appendVector8<Buffer: RangeReplaceableCollection>(
        _ bytes: [Byte],
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(Byte(UInt8(truncatingIfNeeded: bytes.count)))
        buffer.append(contentsOf: bytes)
    }

    static func appendVector16<Buffer: RangeReplaceableCollection>(
        _ bytes: [Byte],
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        UInt16(truncatingIfNeeded: bytes.count).bytes(into: &buffer, endianness: .big)
        buffer.append(contentsOf: bytes)
    }

    static func appendUInt24<Buffer: RangeReplaceableCollection>(
        _ value: Int,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(Byte(UInt8(truncatingIfNeeded: value >> 16)))
        buffer.append(Byte(UInt8(truncatingIfNeeded: value >> 8)))
        buffer.append(Byte(UInt8(truncatingIfNeeded: value)))
    }

    static func appendVector24<Buffer: RangeReplaceableCollection>(
        _ bytes: [Byte],
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        appendUInt24(bytes.count, into: &buffer)
        buffer.append(contentsOf: bytes)
    }
}
