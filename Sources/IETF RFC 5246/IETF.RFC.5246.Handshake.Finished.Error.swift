extension IETF.RFC.`5246`.Handshake.Finished {
    @frozen public enum Error: Swift.Error, Sendable, Equatable {
        case verifyDataLength(_ count: Int)
    }
}
