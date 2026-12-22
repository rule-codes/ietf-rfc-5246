extension IETF.RFC.`5246`.Handshake.Finished {
    @frozen public enum Error: Swift.Error, Equatable {
        case verifyDataLength(_ count: Int)
    }
}

extension IETF.RFC.`5246`.Handshake.Finished.Error: Swift.Hashable {}
