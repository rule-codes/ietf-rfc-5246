public import Binary
internal import CPU
public import IETF_RFC_9846

internal import struct Cardinal.Cardinal

extension IETF.RFC.`5246`.Handshake {
    @frozen public struct Finished: Hashable {
        public let verifyData: [Byte]

        public init(verifyData: [Byte]) throws(Error) {
            guard verifyData.count == Self.verifyDataLength else {
                throw .verifyDataLength(verifyData.count)
            }
            self.verifyData = verifyData
        }

        init(__unchecked: Void, verifyData: [Byte]) {
            self.verifyData = verifyData
        }
    }
}

extension IETF.RFC.`5246`.Handshake.Finished {
    public static let handshakeType: IETF.RFC.`9846`.Handshake.MessageType = .finished

    public static let verifyDataLength = 12

    public init(
        sender: Sender,
        masterSecret: IETF.RFC.`5246`.MasterSecret,
        handshakeHash: [Byte],
        prf: IETF.RFC.`5246`.PRF
    ) {
        let secret = masterSecret.bytes
        unsafe CPU.Secret.mark(secret.span.bytes)
        self.init(
            __unchecked: (),
            verifyData: prf(
                secret: secret,
                label: sender.label,
                seed: handshakeHash,
                count: Cardinal(UInt(bitPattern: Self.verifyDataLength))
            )
        )
    }

    public var message: IETF.RFC.`9846`.Handshake.Message {
        get throws(IETF.RFC.`9846`.Handshake.Message.Error) {
            try IETF.RFC.`5246`.Handshake.message(Self.handshakeType, self)
        }
    }
}

extension IETF.RFC.`5246`.Handshake.Finished: Binary.Serializable {
    @inlinable
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ finished: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(contentsOf: finished.verifyData)
    }

    @inlinable
    public init<Bytes: Swift.Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(verifyData: Array(bytes))
    }
}
