public import struct Cardinal.Cardinal

extension IETF.RFC.`5246`.KeyBlock {
    @frozen public struct Lengths: Hashable {
        public let macKey: Cardinal

        public let key: Cardinal

        public let iv: Cardinal

        public init(macKey: UInt8, key: UInt8, iv: UInt8) {
            self.macKey = Cardinal(macKey)
            self.key = Cardinal(key)
            self.iv = Cardinal(iv)
        }
    }
}

extension IETF.RFC.`5246`.KeyBlock.Lengths {
    public var count: Cardinal {
        let half = macKey.add.saturating(key).add.saturating(iv)
        return half.add.saturating(half)
    }
}
