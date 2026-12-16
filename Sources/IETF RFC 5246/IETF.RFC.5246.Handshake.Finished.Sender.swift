extension IETF.RFC.`5246`.Handshake.Finished {
    @frozen public enum Sender: Sendable, Hashable {
        case client

        case server
    }
}

extension IETF.RFC.`5246`.Handshake.Finished.Sender {
    public var label: IETF.RFC.`5246`.PRF.Label {
        switch self {
        case .client: .clientFinished
        case .server: .serverFinished
        }
    }
}
