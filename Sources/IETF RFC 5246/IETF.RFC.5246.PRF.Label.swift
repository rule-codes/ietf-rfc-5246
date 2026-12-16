public import Binary

extension IETF.RFC.`5246`.PRF {
    @frozen public struct Label: Sendable, Hashable {
        public let bytes: [Byte]

        public init(_ text: String) {
            self.bytes = text.utf8.map { Byte($0) }
        }
    }
}

extension IETF.RFC.`5246`.PRF.Label {
    public static let masterSecret = Self("master secret")

    public static let keyExpansion = Self("key expansion")

    public static let clientFinished = Self("client finished")

    public static let serverFinished = Self("server finished")
}
