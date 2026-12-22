extension IETF.RFC.`5246`.Handshake.Certificate {
    @frozen public enum Error: Swift.Error, Equatable {
        case emptyCertificate

        case certificateTooLong(_ count: Int)

        case listTooLong(_ count: Int)

        case truncated

        case trailingData(_ remaining: Int)
    }
}

extension IETF.RFC.`5246`.Handshake.Certificate.Error {
    init(_ error: IETF.RFC.`5246`.Wire.Error) {
        switch error {
        case .truncated: self = .truncated
        case .trailingData(let remaining): self = .trailingData(remaining)
        }
    }
}

extension IETF.RFC.`5246`.Handshake.Certificate.Error: Swift.Hashable {}
