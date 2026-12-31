import Binary
import IETF_RFC_2104
import IETF_RFC_9846
import Testing

import struct Cardinal.Cardinal

@testable import IETF_RFC_5246

enum `IETF.RFC.5246 Tests` {}

extension `IETF.RFC.5246 Tests` {
    enum Hash {
        case sha256
        case sha384
        case sha512

        var prf: IETF.RFC.`5246`.PRF {
            let hmac: IETF.RFC.`2104`.HMAC
            switch self {
            case .sha256: hmac = IETF.RFC.`2104`.HMAC(.sha256)
            case .sha384: hmac = IETF.RFC.`2104`.HMAC(.sha384)
            case .sha512: hmac = IETF.RFC.`2104`.HMAC(.sha512)
            }
            return IETF.RFC.`5246`.PRF { key, message in
                hmac.code(for: message.map(\.underlying), key: key.map(\.underlying)).map(Byte.init(bitPattern:))
            }
        }
    }

    struct SP800135Vector: Sendable {
        let hash: Hash
        let keyBlockLength: Cardinal
        let preMasterSecret: String
        let clientHelloRandom: String
        let serverHelloRandom: String
        let clientRandom: String
        let serverRandom: String
        let masterSecret: String
        let keyBlock: String
    }

    static func bytes(_ hex: String) -> [Byte] {
        let digits = Array(hex.utf8)
        func value(_ digit: UInt8) -> UInt8 {
            switch digit {
            case UInt8(ascii: "0")...UInt8(ascii: "9"): digit - UInt8(ascii: "0")
            case UInt8(ascii: "a")...UInt8(ascii: "f"): digit - UInt8(ascii: "a") + 10
            default: digit - UInt8(ascii: "A") + 10
            }
        }
        return stride(from: 0, to: digits.count, by: 2).map { index in
            Byte((value(digits[index]) << 4) | value(digits[index + 1]))
        }
    }

    static func random(_ hex: String) throws(IETF.RFC.`5246`.Random.Error) -> IETF.RFC.`5246`.Random {
        try IETF.RFC.`5246`.Random(bytes(hex))
    }
}

extension `IETF.RFC.5246 Tests` {
    @Suite
    struct `SP 800-135 TLS 1.2 key derivation` {
        @Test(arguments: `IETF.RFC.5246 Tests`.sp800135.indices)
        func `Session secret and key block match the ACVP vector`(index: Int) throws {
            let vector = `IETF.RFC.5246 Tests`.sp800135[index]
            let prf = vector.hash.prf
            let masterSecret = IETF.RFC.`5246`.MasterSecret(
                preMasterSecret: `IETF.RFC.5246 Tests`.bytes(vector.preMasterSecret),
                clientRandom: try `IETF.RFC.5246 Tests`.random(vector.clientHelloRandom),
                serverRandom: try `IETF.RFC.5246 Tests`.random(vector.serverHelloRandom),
                prf: prf
            )
            #expect(masterSecret.bytes == `IETF.RFC.5246 Tests`.bytes(vector.masterSecret))

            let keyBlock = masterSecret.keyBlock(
                serverRandom: try `IETF.RFC.5246 Tests`.random(vector.serverRandom),
                clientRandom: try `IETF.RFC.5246 Tests`.random(vector.clientRandom),
                count: vector.keyBlockLength,
                prf: prf
            )
            #expect(keyBlock == `IETF.RFC.5246 Tests`.bytes(vector.keyBlock))
        }

        @Test
        func `Every TLS 1.2 group of the ACVP file is present`() {
            #expect(`IETF.RFC.5246 Tests`.sp800135.count == 120)
        }
    }

    @Suite
    struct `Key block` {
        @Test
        func `Keys are cut in the order of section 6.3`() throws {
            let vector = `IETF.RFC.5246 Tests`.sp800135[0]
            let prf = vector.hash.prf
            let masterSecret = try IETF.RFC.`5246`.MasterSecret(bytes: `IETF.RFC.5246 Tests`.bytes(vector.masterSecret))
            let lengths = IETF.RFC.`5246`.KeyBlock.Lengths(macKey: 0, key: 16, iv: 4)
            let block = masterSecret.keyBlock(
                serverRandom: try `IETF.RFC.5246 Tests`.random(vector.serverRandom),
                clientRandom: try `IETF.RFC.5246 Tests`.random(vector.clientRandom),
                lengths: lengths,
                prf: prf
            )
            let raw = `IETF.RFC.5246 Tests`.bytes(vector.keyBlock)
            #expect(lengths.count == 40)
            #expect(IETF.RFC.`5246`.KeyBlock.Lengths(macKey: .max, key: .max, iv: .max).count == 1530)
            #expect(block.clientWriteMACKey.isEmpty)
            #expect(block.clientWriteKey == Array(raw[0..<16]))
            #expect(block.serverWriteKey == Array(raw[16..<32]))
            #expect(block.clientWriteIV == Array(raw[32..<36]))
            #expect(block.serverWriteIV == Array(raw[36..<40]))
        }

        @Test
        func `Key blocks are equal when every key is`() {
            let lengths = IETF.RFC.`5246`.KeyBlock.Lengths(macKey: 32, key: 16, iv: 4)
            let bytes = (0..<104).map { Byte(UInt8($0)) }
            let block = IETF.RFC.`5246`.KeyBlock(bytes, lengths: lengths)
            let same = IETF.RFC.`5246`.KeyBlock(bytes, lengths: lengths)
            #expect(block.serverWriteMACKey == Array(bytes[32..<64]))
            #expect(block == same)
            #expect(block.hashValue == same.hashValue)
            #expect(block != IETF.RFC.`5246`.KeyBlock(bytes.dropLast() + [Byte(0)], lengths: lengths))
            #expect(block != IETF.RFC.`5246`.KeyBlock(bytes, lengths: .init(macKey: 20, key: 16, iv: 4)))
        }

        @Test
        func `Session secrets are equal when their bytes are`() throws {
            let bytes = (0..<48).map { Byte(UInt8($0)) }
            let secret = try IETF.RFC.`5246`.MasterSecret(bytes: bytes)
            let same = try IETF.RFC.`5246`.MasterSecret(bytes: bytes)
            #expect(secret == same)
            #expect(secret.hashValue == same.hashValue)
            #expect(try secret != IETF.RFC.`5246`.MasterSecret(bytes: bytes.dropLast() + [Byte(0)]))
        }

        @Test
        func `A session secret must be 48 bytes`() {
            #expect(throws: IETF.RFC.`5246`.MasterSecret.Error.length(47)) {
                try IETF.RFC.`5246`.MasterSecret(bytes: Array(repeating: Byte(0), count: 47))
            }
        }

        @Test
        func `A random must be 32 bytes`() {
            #expect(throws: IETF.RFC.`5246`.Random.Error.length(31)) {
                try IETF.RFC.`5246`.Random(Array(repeating: Byte(0), count: 31))
            }
        }
    }

    @Suite
    struct `PRF` {
        @Test
        func `The PRF of a label and seed expands their concatenation`() {
            let prf = `IETF.RFC.5246 Tests`.Hash.sha256.prf
            let secret = Array(repeating: Byte(7), count: 48)
            let seed = Array(repeating: Byte(9), count: 32)
            let label = IETF.RFC.`5246`.PRF.Label.clientFinished
            #expect(
                prf.expand(secret: secret, seed: label.bytes + seed, count: 100)
                    == prf(secret: secret, label: label, seed: seed, count: 100)
            )
        }

        @Test(arguments: [0, 1, 31, 32, 33, 64, 65])
        func `A shorter output is the beginning of a longer one`(count: Int) throws {
            let prf = `IETF.RFC.5246 Tests`.Hash.sha256.prf
            let secret = Array(repeating: Byte(7), count: 48)
            let seed = Array(repeating: Byte(9), count: 32)
            let long = prf(secret: secret, label: .keyExpansion, seed: seed, count: 100)
            #expect(
                prf(secret: secret, label: .keyExpansion, seed: seed, count: try Cardinal(count))
                    == Array(long.prefix(count))
            )
        }
    }

    @Suite
    struct `Finished` {
        @Test
        func `Verify data is the first 12 bytes of the PRF with the sender's label`() throws {
            let prf = Hash.sha256.prf
            let masterSecret = try IETF.RFC.`5246`.MasterSecret(bytes: Array(repeating: Byte(7), count: 48))
            let hash = Array(repeating: Byte(9), count: 32)
            let client = IETF.RFC.`5246`.Handshake.Finished(
                sender: .client,
                masterSecret: masterSecret,
                handshakeHash: hash,
                prf: prf
            )
            let server = IETF.RFC.`5246`.Handshake.Finished(
                sender: .server,
                masterSecret: masterSecret,
                handshakeHash: hash,
                prf: prf
            )
            #expect(client.verifyData == prf(secret: masterSecret.bytes, label: .clientFinished, seed: hash, count: 12))
            #expect(client.verifyData != server.verifyData)
            let message = try client.message
            #expect(message.type == .finished)
            #expect(message.bytes.count == 16)
            #expect(try IETF.RFC.`5246`.Handshake.Finished(binary: message.body) == client)
        }

        @Test
        func `Verify data of another length is refused`() {
            #expect(throws: IETF.RFC.`5246`.Handshake.Finished.Error.verifyDataLength(32)) {
                try IETF.RFC.`5246`.Handshake.Finished(verifyData: Array(repeating: Byte(0), count: 32))
            }
        }
    }

    @Suite
    struct `Record` {
        @Test
        func `Additional data is sequence number, type, version and length`() throws {
            let plaintext = try IETF.RFC.`9846`.Record(
                contentType: .applicationData,
                fragment: Array(repeating: Byte(0), count: 0x0123)
            )
            let data = IETF.RFC.`5246`.Record.AdditionalData(sequenceNumber: 0x0102_0304_0506_0708, plaintext: plaintext)
            #expect(data.bytes == `IETF.RFC.5246 Tests`.bytes("01020304050607081703030123"))
        }

        @Test
        func `ChangeCipherSpec is the one byte 1`() throws {
            #expect(IETF.RFC.`5246`.ChangeCipherSpec().bytes == [Byte(1)])
            #expect(try IETF.RFC.`5246`.ChangeCipherSpec(binary: [Byte(1)]) == IETF.RFC.`5246`.ChangeCipherSpec())
            #expect(throws: IETF.RFC.`5246`.ChangeCipherSpec.Error.type(2)) {
                try IETF.RFC.`5246`.ChangeCipherSpec(binary: [Byte(2)])
            }
            #expect(throws: IETF.RFC.`5246`.ChangeCipherSpec.Error.trailingData(1)) {
                try IETF.RFC.`5246`.ChangeCipherSpec(binary: [Byte(1), Byte(1)])
            }
            #expect(throws: IETF.RFC.`5246`.ChangeCipherSpec.Error.truncated) {
                try IETF.RFC.`5246`.ChangeCipherSpec(binary: [Byte]())
            }
        }
    }

    @Suite
    struct `Handshake messages` {
        @Test
        func `Code points that TLS 1.3 does not hold`() {
            #expect(IETF.RFC.`5246`.Handshake.HelloRequest.handshakeType == .init(rawValue: 0))
            #expect(IETF.RFC.`5246`.Handshake.ServerHelloDone.handshakeType == .init(rawValue: 14))
            #expect(IETF.RFC.`5246`.Alert.noRenegotiation == .init(rawValue: 100))
        }

        @Test
        func `Empty messages have empty bodies`() throws {
            #expect(try IETF.RFC.`5246`.Handshake.ServerHelloDone().message.bytes == `IETF.RFC.5246 Tests`.bytes("0E000000"))
            #expect(try IETF.RFC.`5246`.Handshake.HelloRequest().message.bytes == `IETF.RFC.5246 Tests`.bytes("00000000"))
            #expect(throws: IETF.RFC.`5246`.Handshake.ServerHelloDone.Error.trailingData(1)) {
                try IETF.RFC.`5246`.Handshake.ServerHelloDone(binary: [Byte(0)])
            }
            #expect(try IETF.RFC.`5246`.Handshake.ServerHelloDone(binary: [Byte]()) == .init())
            #expect(try IETF.RFC.`5246`.Handshake.HelloRequest(binary: [Byte]()) == .init())
            #expect(throws: IETF.RFC.`5246`.Handshake.HelloRequest.Error.trailingData(1)) {
                try IETF.RFC.`5246`.Handshake.HelloRequest(binary: [Byte(0)])
            }
        }

        @Test
        func `Certificate round trips`() throws {
            let certificate = try IETF.RFC.`5246`.Handshake.Certificate(
                certificates: [[Byte(0x30), Byte(0x01)], [Byte(0x30)]]
            )
            #expect(certificate.bytes == `IETF.RFC.5246 Tests`.bytes("00000900000230010000013 0".filter { $0 != " " }))
            #expect(try IETF.RFC.`5246`.Handshake.Certificate(binary: certificate.bytes) == certificate)
            let message = try certificate.message
            #expect(message.type == .certificate)
            #expect(message.body == certificate.bytes)
            #expect(try IETF.RFC.`5246`.Handshake.Certificate(certificates: []).bytes == `IETF.RFC.5246 Tests`.bytes("000000"))
        }

        @Test
        func `Certificate refuses an empty certificate and truncated input`() {
            #expect(throws: IETF.RFC.`5246`.Handshake.Certificate.Error.emptyCertificate) {
                try IETF.RFC.`5246`.Handshake.Certificate(certificates: [[]])
            }
            let bytes = `IETF.RFC.5246 Tests`.bytes("000005000002300100")
            #expect(throws: IETF.RFC.`5246`.Handshake.Certificate.Error.truncated) {
                try IETF.RFC.`5246`.Handshake.Certificate(binary: Array(bytes.prefix(4)))
            }
            #expect(throws: IETF.RFC.`5246`.Handshake.Certificate.Error.truncated) {
                try IETF.RFC.`5246`.Handshake.Certificate(binary: Array(bytes.prefix(2)))
            }
            #expect(throws: IETF.RFC.`5246`.Handshake.Certificate.Error.trailingData(1)) {
                try IETF.RFC.`5246`.Handshake.Certificate(binary: `IETF.RFC.5246 Tests`.bytes("00000000"))
            }
        }

        @Test
        func `A certificate and the list of them each have a length of 24 bits`() throws {
            let largest = Array(repeating: Byte(0x30), count: 0xFF_FFFF)
            let fits = Array(largest.dropLast(3))
            #expect(try IETF.RFC.`5246`.Handshake.Certificate(certificates: [fits]).certificates == [fits])
            #expect(throws: IETF.RFC.`5246`.Handshake.Certificate.Error.listTooLong(0x100_0000)) {
                try IETF.RFC.`5246`.Handshake.Certificate(certificates: [fits + [Byte(0)]])
            }
            #expect(throws: IETF.RFC.`5246`.Handshake.Certificate.Error.listTooLong(3 * 0x100_0002)) {
                try IETF.RFC.`5246`.Handshake.Certificate(certificates: [largest, largest, largest])
            }
            #expect(throws: IETF.RFC.`5246`.Handshake.Certificate.Error.certificateTooLong(0x100_0000)) {
                try IETF.RFC.`5246`.Handshake.Certificate(certificates: [largest + [Byte(0)]])
            }
        }

        @Test
        func `CertificateRequest round trips`() throws {
            let request = try IETF.RFC.`5246`.Handshake.CertificateRequest(
                certificateTypes: [.rsaSign],
                supportedSignatureAlgorithms: [.rsaPkcs1Sha256, .ecdsaSecp256r1Sha256],
                certificateAuthorities: [[Byte(0x30), Byte(0x00)]]
            )
            #expect(request.bytes == `IETF.RFC.5246 Tests`.bytes("01010004040104030004000230 00".filter { $0 != " " }))
            #expect(try IETF.RFC.`5246`.Handshake.CertificateRequest(binary: request.bytes) == request)
            let message = try request.message
            #expect(message.type == .certificateRequest)
            #expect(message.body == request.bytes)
            #expect(throws: IETF.RFC.`5246`.Handshake.CertificateRequest.Error.truncated) {
                try IETF.RFC.`5246`.Handshake.CertificateRequest(binary: Array(request.bytes.dropLast()))
            }
            #expect(throws: IETF.RFC.`5246`.Handshake.CertificateRequest.Error.trailingData(1)) {
                try IETF.RFC.`5246`.Handshake.CertificateRequest(binary: request.bytes + [Byte(0)])
            }
        }

        @Test
        func `Distinguished names and the list of them each have a length of 16 bits`() throws {
            func request(_ lengths: Int...) throws(IETF.RFC.`5246`.Handshake.CertificateRequest.Error) -> [Int] {
                try IETF.RFC.`5246`.Handshake.CertificateRequest(
                    certificateTypes: [.rsaSign],
                    supportedSignatureAlgorithms: [.rsaPkcs1Sha256],
                    certificateAuthorities: lengths.map { Array(repeating: Byte(0x30), count: $0) }
                ).certificateAuthorities.map(\.count)
            }
            #expect(try request(1, 0xFFFA) == [1, 0xFFFA])
            #expect(throws: IETF.RFC.`5246`.Handshake.CertificateRequest.Error.certificateAuthoritiesTooLong(0x1_0000)) {
                try request(1, 0xFFFB)
            }
            #expect(throws: IETF.RFC.`5246`.Handshake.CertificateRequest.Error.certificateAuthoritiesTooLong(0x1_0001)) {
                try request(0xFFFF)
            }
            #expect(throws: IETF.RFC.`5246`.Handshake.CertificateRequest.Error.distinguishedNameLength(0)) {
                try request(0)
            }
            #expect(throws: IETF.RFC.`5246`.Handshake.CertificateRequest.Error.distinguishedNameLength(0x1_0000)) {
                try request(0x1_0000)
            }
        }

        @Test
        func `CertificateRequest needs a certificate type and a signature algorithm`() {
            #expect(throws: IETF.RFC.`5246`.Handshake.CertificateRequest.Error.certificateTypesCount(0)) {
                try IETF.RFC.`5246`.Handshake.CertificateRequest(
                    certificateTypes: [],
                    supportedSignatureAlgorithms: [.rsaPkcs1Sha256]
                )
            }
            #expect(throws: IETF.RFC.`5246`.Handshake.CertificateRequest.Error.signatureAlgorithmsCount(0)) {
                try IETF.RFC.`5246`.Handshake.CertificateRequest(
                    certificateTypes: [.rsaSign],
                    supportedSignatureAlgorithms: []
                )
            }
        }

        @Test
        func `DigitallySigned round trips`() throws {
            let signed = try IETF.RFC.`5246`.DigitallySigned(
                algorithm: .ecdsaSecp256r1Sha256,
                signature: [Byte(1), Byte(2)]
            )
            #expect(signed.bytes == `IETF.RFC.5246 Tests`.bytes("040300020102"))
            #expect(try IETF.RFC.`5246`.DigitallySigned(binary: signed.bytes) == signed)
            #expect(throws: IETF.RFC.`5246`.DigitallySigned.Error.trailingData(1)) {
                try IETF.RFC.`5246`.DigitallySigned(binary: signed.bytes + [Byte(0)])
            }
            for count in signed.bytes.indices {
                #expect(throws: IETF.RFC.`5246`.DigitallySigned.Error.truncated) {
                    try IETF.RFC.`5246`.DigitallySigned(binary: Array(signed.bytes.prefix(count)))
                }
            }
        }

        @Test
        func `A signature has a length of 16 bits`() throws {
            let largest = Array(repeating: Byte(1), count: 0xFFFF)
            let signed = try IETF.RFC.`5246`.DigitallySigned(algorithm: .ecdsaSecp256r1Sha256, signature: largest)
            #expect(try IETF.RFC.`5246`.DigitallySigned(binary: signed.bytes) == signed)
            #expect(throws: IETF.RFC.`5246`.DigitallySigned.Error.signatureTooLong(0x1_0000)) {
                try IETF.RFC.`5246`.DigitallySigned(algorithm: .ecdsaSecp256r1Sha256, signature: largest + [Byte(1)])
            }
        }
    }
}
