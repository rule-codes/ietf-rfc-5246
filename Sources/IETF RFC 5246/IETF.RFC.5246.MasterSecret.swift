public import Binary

public import struct Cardinal.Cardinal

extension IETF.RFC.`5246` {
    @frozen public struct MasterSecret: Hashable {
        public let bytes: [Byte]

        public init(bytes: [Byte]) throws(Error) {
            guard bytes.count == Self.count else { throw .length(bytes.count) }
            self.bytes = bytes
        }

        init(__unchecked: Void, bytes: [Byte]) {
            self.bytes = bytes
        }
    }
}

extension IETF.RFC.`5246`.MasterSecret {
    public static let count = 48

    public init(
        preMasterSecret: [Byte],
        clientRandom: IETF.RFC.`5246`.Random,
        serverRandom: IETF.RFC.`5246`.Random,
        prf: IETF.RFC.`5246`.PRF
    ) {
        self.init(
            preMasterSecret: preMasterSecret,
            label: .masterSecret,
            seed: clientRandom.bytes + serverRandom.bytes,
            prf: prf
        )
    }

    public init(
        preMasterSecret: [Byte],
        label: IETF.RFC.`5246`.PRF.Label,
        seed: [Byte],
        prf: IETF.RFC.`5246`.PRF
    ) {
        self.init(
            __unchecked: (),
            bytes: prf(secret: preMasterSecret, label: label, seed: seed, count: Cardinal(UInt(bitPattern: Self.count)))
        )
    }

    public func keyBlock(
        serverRandom: IETF.RFC.`5246`.Random,
        clientRandom: IETF.RFC.`5246`.Random,
        count: Cardinal,
        prf: IETF.RFC.`5246`.PRF
    ) -> [Byte] {
        prf(secret: bytes, label: .keyExpansion, seed: serverRandom.bytes + clientRandom.bytes, count: count)
    }

    public func keyBlock(
        serverRandom: IETF.RFC.`5246`.Random,
        clientRandom: IETF.RFC.`5246`.Random,
        lengths: IETF.RFC.`5246`.KeyBlock.Lengths,
        prf: IETF.RFC.`5246`.PRF
    ) -> IETF.RFC.`5246`.KeyBlock {
        IETF.RFC.`5246`.KeyBlock(
            keyBlock(serverRandom: serverRandom, clientRandom: clientRandom, count: lengths.count, prf: prf),
            lengths: lengths
        )
    }
}
