internal import Binary
public import IETF_RFC_8446

extension IETF.RFC.`5246` {
    @frozen public enum Handshake {}
}

extension IETF.RFC.`5246`.Handshake {
    static func message<Body: Binary.Serializable>(
        _ type: IETF.RFC.`8446`.Handshake.MessageType,
        _ body: Body
    ) throws(IETF.RFC.`8446`.Handshake.Message.Error) -> IETF.RFC.`8446`.Handshake.Message {
        try IETF.RFC.`8446`.Handshake.Message(type: type, body: body.bytes)
    }
}
