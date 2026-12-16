extension IETF.RFC.`5246`.MasterSecret {
    @frozen public enum Error: Swift.Error, Sendable, Equatable {
        case length(_ count: Int)
    }
}
