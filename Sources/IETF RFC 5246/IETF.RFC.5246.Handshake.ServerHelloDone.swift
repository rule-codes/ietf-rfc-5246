public import Binary
public import IETF_RFC_8446

extension IETF.RFC.`5246`.Handshake {
    @frozen public struct ServerHelloDone: Sendable, Hashable {
        public init() {}
    }
}

extension IETF.RFC.`5246`.Handshake.ServerHelloDone {
    public static let handshakeType = IETF.RFC.`8446`.Handshake.MessageType(rawValue: 14)

    public var message: IETF.RFC.`8446`.Handshake.Message {
        get throws(IETF.RFC.`8446`.Handshake.Message.Error) {
            try IETF.RFC.`5246`.Handshake.message(Self.handshakeType, self)
        }
    }
}

extension IETF.RFC.`5246`.Handshake.ServerHelloDone: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ message: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {}

    public init<Bytes: Swift.Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard bytes.isEmpty else { throw .trailingData(bytes.count) }
        self.init()
    }
}
