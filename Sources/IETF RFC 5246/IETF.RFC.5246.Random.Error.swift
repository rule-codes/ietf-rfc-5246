extension IETF.RFC.`5246`.Random {
    @frozen public enum Error: Swift.Error, Equatable {
        case length(_ count: Int)
    }
}

extension IETF.RFC.`5246`.Random.Error: Swift.Hashable {}
