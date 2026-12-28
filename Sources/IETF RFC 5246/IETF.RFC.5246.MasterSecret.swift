public import Binary
internal import CPU

public import struct Cardinal.Cardinal

extension IETF.RFC.`5246` {
    public struct MasterSecret: Sendable {
        private let storage: Storage

        public init(bytes: [Byte]) throws(Error) {
            unsafe CPU.Secret.mark(bytes.span.bytes)
            guard bytes.count == Self.count else { throw .length(bytes.count) }
            self.storage = Storage(bytes)
        }

        init(__unchecked: Void, bytes: [Byte]) {
            self.storage = Storage(bytes)
        }
    }
}

extension IETF.RFC.`5246`.MasterSecret {
    @safe
    private final class Storage: Sendable {
        // SAFETY: written only by `init` and by `deinit`, which runs once no other reference is left
        nonisolated(unsafe) private(set) var bytes: [Byte]

        init(_ bytes: [Byte]) {
            unsafe self.bytes = bytes
        }

        deinit {
            unsafe CPU.Secret.wipe(&bytes)
        }
    }

    public var bytes: [Byte] { unsafe storage.bytes }
}

extension IETF.RFC.`5246`.MasterSecret: Swift.Hashable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        let left = lhs.bytes
        let right = rhs.bytes
        unsafe CPU.Secret.mark(left.span.bytes)
        unsafe CPU.Secret.mark(right.span.bytes)
        guard left.count == right.count else { return false }
        var difference: UInt8 = 0
        for index in left.indices {
            difference |= left[index].underlying ^ right[index].underlying
        }
        return CPU.Secret.release(difference) == 0
    }

    public func hash(into hasher: inout Swift.Hasher) {
        hasher.combine(bytes)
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
        unsafe CPU.Secret.mark(preMasterSecret.span.bytes)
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
        let secret = bytes
        unsafe CPU.Secret.mark(secret.span.bytes)
        return prf(secret: secret, label: .keyExpansion, seed: serverRandom.bytes + clientRandom.bytes, count: count)
    }

    public func keyBlock(
        serverRandom: IETF.RFC.`5246`.Random,
        clientRandom: IETF.RFC.`5246`.Random,
        lengths: IETF.RFC.`5246`.KeyBlock.Lengths,
        prf: IETF.RFC.`5246`.PRF
    ) -> IETF.RFC.`5246`.KeyBlock {
        var block = keyBlock(serverRandom: serverRandom, clientRandom: clientRandom, count: lengths.count, prf: prf)
        defer { CPU.Secret.wipe(&block) }
        unsafe CPU.Secret.mark(block.span.bytes)
        return IETF.RFC.`5246`.KeyBlock(block, lengths: lengths)
    }
}
