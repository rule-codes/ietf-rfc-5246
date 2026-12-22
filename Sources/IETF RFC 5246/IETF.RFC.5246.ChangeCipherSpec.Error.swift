extension IETF.RFC.`5246`.ChangeCipherSpec {
    @frozen public enum Error: Swift.Error, Equatable {
        case truncated

        case type(_ value: UInt8)

        case trailingData(_ remaining: Int)
    }
}

extension IETF.RFC.`5246`.ChangeCipherSpec.Error: Swift.Hashable {}
