extension IETF.RFC.`5246`.Handshake.HelloRequest {
    @frozen public enum Error: Swift.Error, Equatable {
        case trailingData(_ remaining: Int)
    }
}

extension IETF.RFC.`5246`.Handshake.HelloRequest.Error: Swift.Hashable {}
