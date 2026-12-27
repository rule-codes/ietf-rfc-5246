public import Binary
public import IETF_RFC_9846

extension IETF.RFC.`5246`.Record {
    @frozen public struct AdditionalData: Hashable {
        public let sequenceNumber: UInt64

        public let header: [Byte]

        public init(sequenceNumber: UInt64, plaintext: IETF.RFC.`9846`.Record) {
            var header: [Byte] = []
            header.reserveCapacity(5)
            header.append(Byte(plaintext.contentType.rawValue))
            plaintext.legacyVersion.serialize(into: &header)
            UInt16(truncatingIfNeeded: plaintext.fragment.count).bytes(into: &header, endianness: .big)
            self.sequenceNumber = sequenceNumber
            self.header = header
        }
    }
}

extension IETF.RFC.`5246`.Record.AdditionalData: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ data: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        data.sequenceNumber.bytes(into: &buffer, endianness: .big)
        buffer.append(contentsOf: data.header)
    }
}
