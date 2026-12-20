public import struct Cardinal.Cardinal

extension IETF.RFC.`5246`.KeyBlock {
    @frozen public struct Lengths: Sendable, Hashable {
        public let macKey: Cardinal

        public let key: Cardinal

        public let iv: Cardinal

        public init(macKey: Cardinal, key: Cardinal, iv: Cardinal) {
            self.macKey = macKey
            self.key = key
            self.iv = iv
        }
    }
}

extension IETF.RFC.`5246`.KeyBlock.Lengths {
    public var count: Cardinal {
        let half = macKey + key + iv
        return half + half
    }
}
