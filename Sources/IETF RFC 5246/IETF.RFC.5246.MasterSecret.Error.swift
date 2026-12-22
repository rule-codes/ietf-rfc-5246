extension IETF.RFC.`5246`.MasterSecret {
    @frozen public enum Error: Swift.Error, Equatable {
        case length(_ count: Int)
    }
}

extension IETF.RFC.`5246`.MasterSecret.Error: Swift.Hashable {}
