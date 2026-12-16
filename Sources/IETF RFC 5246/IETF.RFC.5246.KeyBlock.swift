public import Binary

extension IETF.RFC.`5246` {
    @frozen public struct KeyBlock: Sendable, Hashable {
        public let clientWriteMACKey: [Byte]

        public let serverWriteMACKey: [Byte]

        public let clientWriteKey: [Byte]

        public let serverWriteKey: [Byte]

        public let clientWriteIV: [Byte]

        public let serverWriteIV: [Byte]

        init(_ bytes: [Byte], lengths: Lengths) {
            var index = 0
            func next(_ count: Int) -> [Byte] {
                defer { index += count }
                return Array(bytes[index..<index + count])
            }
            self.clientWriteMACKey = next(lengths.macKey)
            self.serverWriteMACKey = next(lengths.macKey)
            self.clientWriteKey = next(lengths.key)
            self.serverWriteKey = next(lengths.key)
            self.clientWriteIV = next(lengths.iv)
            self.serverWriteIV = next(lengths.iv)
        }
    }
}
