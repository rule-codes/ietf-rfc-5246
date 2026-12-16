public import Binary
public import IETF_RFC_8446

extension IETF.RFC.`5246`.Handshake {
    @frozen public struct Certificate: Sendable, Hashable {
        public let certificates: [[Byte]]

        public init(certificates: [[Byte]]) throws(Error) {
            var length = 0
            for certificate in certificates {
                guard !certificate.isEmpty else { throw .emptyCertificate }
                guard certificate.count <= Self.maximumLength else {
                    throw .certificateTooLong(certificate.count)
                }
                length += 3 + certificate.count
            }
            guard length <= Self.maximumLength else { throw .listTooLong(length) }
            self.certificates = certificates
        }
    }
}

extension IETF.RFC.`5246`.Handshake.Certificate {
    public static let handshakeType: IETF.RFC.`8446`.Handshake.MessageType = .certificate

    static let maximumLength = 0xFF_FFFF

    public var message: IETF.RFC.`8446`.Handshake.Message {
        get throws(IETF.RFC.`8446`.Handshake.Message.Error) {
            try IETF.RFC.`5246`.Handshake.message(Self.handshakeType, self)
        }
    }
}

extension IETF.RFC.`5246`.Handshake.Certificate: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ message: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        var list: [Byte] = []
        for certificate in message.certificates {
            IETF.RFC.`5246`.Wire.appendVector24(certificate, into: &list)
        }
        IETF.RFC.`5246`.Wire.appendVector24(list, into: &buffer)
    }

    public init<Bytes: Swift.Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        var certificates: [[Byte]] = []
        do throws(IETF.RFC.`5246`.Wire.Error) {
            var reader = IETF.RFC.`5246`.Wire.Reader(Array(bytes))
            var list = IETF.RFC.`5246`.Wire.Reader(try reader.vector24())
            try reader.expectEnd()
            while !list.isAtEnd {
                certificates.append(try list.vector24())
            }
        } catch {
            throw Error(error)
        }
        try self.init(certificates: certificates)
    }
}
