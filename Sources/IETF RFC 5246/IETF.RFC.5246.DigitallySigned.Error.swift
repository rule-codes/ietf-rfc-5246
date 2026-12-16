extension IETF.RFC.`5246`.DigitallySigned {
    @frozen public enum Error: Swift.Error, Sendable, Equatable {
        case signatureTooLong(_ count: Int)

        case truncated

        case trailingData(_ remaining: Int)
    }
}
