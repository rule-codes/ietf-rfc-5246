extension IETF.RFC.`5246`.Random {
    @frozen public enum Error: Swift.Error, Sendable, Equatable {
        case length(_ count: Int)
    }
}
