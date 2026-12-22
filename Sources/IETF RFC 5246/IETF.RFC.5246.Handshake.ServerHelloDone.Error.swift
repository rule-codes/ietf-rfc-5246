extension IETF.RFC.`5246`.Handshake.ServerHelloDone {
    @frozen public enum Error: Swift.Error, Equatable {
        case trailingData(_ remaining: Int)
    }
}

extension IETF.RFC.`5246`.Handshake.ServerHelloDone.Error: Swift.Hashable {}
