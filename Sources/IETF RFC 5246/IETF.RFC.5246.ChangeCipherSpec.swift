public import Binary
public import IETF_RFC_9846

extension IETF.RFC.`5246` {
    @frozen public struct ChangeCipherSpec: Hashable {
        public init() {}
    }
}

extension IETF.RFC.`5246`.ChangeCipherSpec {
    public static let contentType: IETF.RFC.`9846`.ContentType = .changeCipherSpec
}

extension IETF.RFC.`5246`.ChangeCipherSpec: Binary.Serializable {
    @inlinable
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ message: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(Byte(1))
    }

    @inlinable
    public init<Bytes: Swift.Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard let first = bytes.first else { throw .truncated }
        guard first.underlying == 1 else { throw .type(first.underlying) }
        guard bytes.count == 1 else { throw .trailingData(bytes.dropFirst().count) }
        self.init()
    }
}
