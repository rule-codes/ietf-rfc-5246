extension IETF.RFC.`5246`.Wire {
    enum Error: Swift.Error, Sendable, Equatable {
        case truncated

        case trailingData(_ remaining: Int)
    }
}
