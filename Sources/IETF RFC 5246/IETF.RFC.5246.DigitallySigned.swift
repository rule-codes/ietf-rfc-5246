public import Binary
public import IETF_RFC_8446

extension IETF.RFC.`5246` {
    @frozen public struct DigitallySigned: Sendable, Hashable {
        public let algorithm: IETF.RFC.`8446`.Extension.SignatureScheme

        public let signature: [Byte]

        public init(algorithm: IETF.RFC.`8446`.Extension.SignatureScheme, signature: [Byte]) throws(Error) {
            guard signature.count <= 0xFFFF else { throw .signatureTooLong(signature.count) }
            self.algorithm = algorithm
            self.signature = signature
        }
    }
}

extension IETF.RFC.`5246`.DigitallySigned: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ signed: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        signed.algorithm.serialize(into: &buffer)
        IETF.RFC.`5246`.Wire.appendVector16(signed.signature, into: &buffer)
    }

    public init<Bytes: Swift.Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let algorithm: UInt16
        let signature: [Byte]
        do throws(IETF.RFC.`5246`.Wire.Error) {
            var reader = IETF.RFC.`5246`.Wire.Reader(Array(bytes))
            algorithm = try reader.uint16()
            signature = try reader.vector16()
            try reader.expectEnd()
        } catch {
            switch error {
            case .truncated: throw .truncated
            case .trailingData(let remaining): throw .trailingData(remaining)
            }
        }
        try self.init(algorithm: IETF.RFC.`8446`.Extension.SignatureScheme(rawValue: algorithm), signature: signature)
    }
}
