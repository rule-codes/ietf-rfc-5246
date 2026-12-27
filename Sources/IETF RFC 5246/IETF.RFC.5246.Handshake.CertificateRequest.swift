public import Binary
public import IETF_RFC_9846

extension IETF.RFC.`5246`.Handshake {
    @frozen public struct CertificateRequest: Hashable {
        public let certificateTypes: [IETF.RFC.`5246`.ClientCertificateType]

        public let supportedSignatureAlgorithms: [IETF.RFC.`9846`.Extension.SignatureScheme]

        public let certificateAuthorities: [[Byte]]

        public init(
            certificateTypes: [IETF.RFC.`5246`.ClientCertificateType],
            supportedSignatureAlgorithms: [IETF.RFC.`9846`.Extension.SignatureScheme],
            certificateAuthorities: [[Byte]] = []
        ) throws(Error) {
            guard (1...0xFF).contains(certificateTypes.count) else {
                throw .certificateTypesCount(certificateTypes.count)
            }
            guard (1...0x7FFF).contains(supportedSignatureAlgorithms.count) else {
                throw .signatureAlgorithmsCount(supportedSignatureAlgorithms.count)
            }
            var length: UInt64 = 0
            for name in certificateAuthorities {
                guard (1...0xFFFF).contains(name.count) else { throw .distinguishedNameLength(name.count) }
                length &+= UInt64(2 + name.count)
            }
            guard length <= 0xFFFF else { throw .certificateAuthoritiesTooLong(Int(clamping: length)) }
            self.certificateTypes = certificateTypes
            self.supportedSignatureAlgorithms = supportedSignatureAlgorithms
            self.certificateAuthorities = certificateAuthorities
        }
    }
}

extension IETF.RFC.`5246`.Handshake.CertificateRequest {
    public static let handshakeType: IETF.RFC.`9846`.Handshake.MessageType = .certificateRequest

    public var message: IETF.RFC.`9846`.Handshake.Message {
        get throws(IETF.RFC.`9846`.Handshake.Message.Error) {
            try IETF.RFC.`5246`.Handshake.message(Self.handshakeType, self)
        }
    }
}

extension IETF.RFC.`5246`.Handshake.CertificateRequest: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ message: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        var types: [Byte] = []
        types.reserveCapacity(message.certificateTypes.count)
        for type in message.certificateTypes {
            type.serialize(into: &types)
        }
        IETF.RFC.`5246`.Wire.appendVector8(types, into: &buffer)
        var algorithms: [Byte] = []
        algorithms.reserveCapacity(2 * message.supportedSignatureAlgorithms.count)
        for algorithm in message.supportedSignatureAlgorithms {
            algorithm.serialize(into: &algorithms)
        }
        IETF.RFC.`5246`.Wire.appendVector16(algorithms, into: &buffer)
        var names: [Byte] = []
        for name in message.certificateAuthorities {
            IETF.RFC.`5246`.Wire.appendVector16(name, into: &names)
        }
        IETF.RFC.`5246`.Wire.appendVector16(names, into: &buffer)
    }

    public init<Bytes: Swift.Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        var types: [IETF.RFC.`5246`.ClientCertificateType] = []
        var algorithms: [IETF.RFC.`9846`.Extension.SignatureScheme] = []
        var names: [[Byte]] = []
        do throws(IETF.RFC.`5246`.Wire.Error) {
            var reader = IETF.RFC.`5246`.Wire.Reader(Array(bytes))
            types = try reader.vector8().map { IETF.RFC.`5246`.ClientCertificateType(rawValue: $0) }
            var algorithmList = IETF.RFC.`5246`.Wire.Reader(try reader.vector16())
            var nameList = IETF.RFC.`5246`.Wire.Reader(try reader.vector16())
            try reader.expectEnd()
            algorithms.reserveCapacity(algorithmList.remaining / 2)
            while !algorithmList.isAtEnd {
                algorithms.append(IETF.RFC.`9846`.Extension.SignatureScheme(rawValue: try algorithmList.uint16()))
            }
            while !nameList.isAtEnd {
                names.append(try nameList.vector16())
            }
        } catch {
            throw Error(error)
        }
        try self.init(
            certificateTypes: types,
            supportedSignatureAlgorithms: algorithms,
            certificateAuthorities: names
        )
    }
}
