extension IETF.RFC.`5246`.DigitallySigned {
    @frozen public enum Error: Swift.Error, Equatable {
        case signatureTooLong(_ count: Int)

        case truncated

        case trailingData(_ remaining: Int)
    }
}

extension IETF.RFC.`5246`.DigitallySigned.Error: Swift.Hashable {}
