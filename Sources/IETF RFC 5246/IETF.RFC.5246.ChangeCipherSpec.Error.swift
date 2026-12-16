extension IETF.RFC.`5246`.ChangeCipherSpec {
    @frozen public enum Error: Swift.Error, Sendable, Equatable {
        case truncated

        case type(_ value: UInt8)

        case trailingData(_ remaining: Int)
    }
}
