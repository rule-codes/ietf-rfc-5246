public import Binary

internal import struct Cardinal.Cardinal

extension IETF.RFC.`5246` {
    @frozen public struct KeyBlock: Hashable {
        public let clientWriteMACKey: [Byte]

        public let serverWriteMACKey: [Byte]

        public let clientWriteKey: [Byte]

        public let serverWriteKey: [Byte]

        public let clientWriteIV: [Byte]

        public let serverWriteIV: [Byte]

        init(_ bytes: [Byte], lengths: Lengths) {
            var rest = bytes[...]
            func next(_ length: Cardinal) -> [Byte] {
                defer { rest = rest.dropFirst(length) }
                return Array(rest.prefix(length))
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
