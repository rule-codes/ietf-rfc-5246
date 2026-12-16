public import Binary

extension IETF.RFC.`5246` {
    @frozen public struct ClientCertificateType: RawRepresentable, Sendable, Hashable {
        public let rawValue: Byte

        public init(rawValue: Byte) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`5246`.ClientCertificateType {
    public static let rsaSign = Self(rawValue: Byte(1))

    public static let dssSign = Self(rawValue: Byte(2))

    public static let rsaFixedDH = Self(rawValue: Byte(3))

    public static let dssFixedDH = Self(rawValue: Byte(4))
}

extension IETF.RFC.`5246`.ClientCertificateType: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(value.rawValue)
    }
}
