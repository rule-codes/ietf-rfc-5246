public import IETF_RFC_8446

extension IETF.RFC.`5246` {
    @frozen public enum Alert {}
}

extension IETF.RFC.`5246`.Alert {
    public static let noRenegotiation = IETF.RFC.`8446`.Alert.Description(rawValue: 100)
}
