extension IETF.RFC.`5246`.Handshake.CertificateRequest {
    @frozen public enum Error: Swift.Error, Equatable {
        case certificateTypesCount(_ count: Int)

        case signatureAlgorithmsCount(_ count: Int)

        case distinguishedNameLength(_ count: Int)

        case certificateAuthoritiesTooLong(_ count: Int)

        case truncated

        case trailingData(_ remaining: Int)
    }
}

extension IETF.RFC.`5246`.Handshake.CertificateRequest.Error {
    init(_ error: IETF.RFC.`5246`.Wire.Error) {
        switch error {
        case .truncated: self = .truncated
        case .trailingData(let remaining): self = .trailingData(remaining)
        }
    }
}

extension IETF.RFC.`5246`.Handshake.CertificateRequest.Error: Swift.Hashable {}
