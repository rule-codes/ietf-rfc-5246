public import IETF_RFC_9846

extension IETF.RFC.`5246` {
    @frozen public enum Alert {}
}

extension IETF.RFC.`5246`.Alert {
    public static let noRenegotiation = IETF.RFC.`9846`.Alert.Description(rawValue: 100)
}
