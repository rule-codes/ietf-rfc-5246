# ietf-rfc-5246

Use this package when you build or parse the TLS 1.2 structures that TLS 1.3 doesn't share, or derive TLS 1.2 secrets, and bring your own cryptography. Start from `IETF.RFC.`5246`.PRF` and `IETF.RFC.`5246`.MasterSecret` for secrets, `IETF.RFC.`5246`.Record.AdditionalData` for AEAD records, and the messages under `IETF.RFC.`5246`.Handshake`, such as `IETF.RFC.`5246`.Handshake.Finished`. The record header, the handshake header, extensions, cipher suites and the ClientHello are the same on the wire as in TLS 1.3: for those, use ietf-rfc-8446. It doesn't run a handshake, protect records or check signatures.

## Laws

- `IETF.RFC.`5246`.PRF` does no cryptography itself. You pass the HMAC of the cipher suite's PRF hash, and it computes P_hash of section 5 over it.
- The master secret is 48 bytes and a random is 32 bytes; other lengths are refused. The key block uses the server random first, the master secret the client random first.
- `IETF.RFC.`5246`.KeyBlock` cuts the key block in the order of section 6.3: client MAC key, server MAC key, client key, server key, client IV, server IV.
- Finished verify_data is 12 bytes, computed with the label of the side that sends it over the hash of the handshake messages before it.
- The additional data of an AEAD record is 13 bytes: the 8-byte sequence number, the content type, the version and the plaintext length, all big-endian.
- Building a message checks each length bound of section 7.4, and parsing must use up every byte. Too few bytes fail as truncated, bytes left over fail as trailing data.
- Signature algorithms are written as the 2-byte code points of RFC 8446 section 4.2.3, which TLS 1.2 shares. Unknown code points are kept.
- Each message names its handshake type, such as 0 for HelloRequest and 14 for ServerHelloDone, as an `IETF.RFC.`8446`.Handshake.MessageType`. `IETF.RFC.`5246`.Alert.noRenegotiation` is the alert 100.
- The AEAD additional data is built from the plaintext record of ietf-rfc-8446, whose header holds the type, version and length.
