extension IETF.RFC.`5246`.KeyBlock {
    @frozen public struct Lengths: Sendable, Hashable {
        public let macKey: Int

        public let key: Int

        public let iv: Int

        public init(macKey: Int, key: Int, iv: Int) {
            self.macKey = max(0, macKey)
            self.key = max(0, key)
            self.iv = max(0, iv)
        }
    }
}

extension IETF.RFC.`5246`.KeyBlock.Lengths {
    public var count: Int { 2 * (macKey + key + iv) }
}
