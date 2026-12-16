extension IETF.RFC.`5246`.Handshake.ServerHelloDone {
    @frozen public enum Error: Swift.Error, Sendable, Equatable {
        case trailingData(_ remaining: Int)
    }
}
