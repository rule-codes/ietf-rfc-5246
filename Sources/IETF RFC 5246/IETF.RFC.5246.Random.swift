public import Binary

extension IETF.RFC.`5246` {
    @frozen public struct Random: Sendable, Hashable {
        public let bytes: [Byte]

        public init(_ bytes: [Byte]) throws(Error) {
            guard bytes.count == Self.count else { throw .length(bytes.count) }
            self.bytes = bytes
        }
    }
}

extension IETF.RFC.`5246`.Random {
    public static let count = 32
}
