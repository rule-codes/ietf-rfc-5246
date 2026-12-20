public import Binary

public import struct Cardinal.Cardinal

extension IETF.RFC.`5246` {
    @frozen public struct PRF: Sendable {
        public let hmac: @Sendable (_ key: [Byte], _ message: [Byte]) -> [Byte]

        public init(hmac: @escaping @Sendable (_ key: [Byte], _ message: [Byte]) -> [Byte]) {
            self.hmac = hmac
        }
    }
}

extension IETF.RFC.`5246`.PRF {
    public func callAsFunction(
        secret: [Byte],
        label: Label,
        seed: [Byte],
        count: Cardinal
    ) -> [Byte] {
        expand(secret: secret, seed: label.bytes + seed, count: count)
    }

    public func expand(secret: [Byte], seed: [Byte], count: Cardinal) -> [Byte] {
        let count = Int(clamping: count)
        var output: [Byte] = []
        output.reserveCapacity(count)
        var a = seed
        while output.count < count {
            a = hmac(secret, a)
            output.append(contentsOf: hmac(secret, a + seed))
        }
        return Array(output.prefix(count))
    }
}
