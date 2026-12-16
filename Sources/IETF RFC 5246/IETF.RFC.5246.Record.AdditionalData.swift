public import Binary
public import IETF_RFC_8446

extension IETF.RFC.`5246`.Record {
    @frozen public struct AdditionalData: Sendable, Hashable {
        public let sequenceNumber: UInt64

        public let header: [Byte]

        public init(sequenceNumber: UInt64, plaintext: IETF.RFC.`8446`.Record) {
            var header: [Byte] = []
            header.reserveCapacity(5 + plaintext.fragment.count)
            plaintext.serialize(into: &header)
            header.removeLast(plaintext.fragment.count)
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
