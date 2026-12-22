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
        expand(secret: secret, head: label.bytes, tail: seed, count: count)
    }

    public func expand(secret: [Byte], seed: [Byte], count: Cardinal) -> [Byte] {
        expand(secret: secret, head: [], tail: seed, count: count)
    }

    private func expand(secret: [Byte], head: [Byte], tail: [Byte], count: Cardinal) -> [Byte] {
        let count = Int(clamping: count)
        var output: [Byte] = []
        output.reserveCapacity(count)
        var message: [Byte] = []
        message.reserveCapacity(Self.digestBound + head.count + tail.count)
        message.append(contentsOf: head)
        message.append(contentsOf: tail)
        var a = hmac(secret, message)
        message.insert(contentsOf: a, at: 0)
        while output.count < count {
            output.append(contentsOf: hmac(secret, message).prefix(count - output.count))
            guard output.count < count else { break }
            let previous = a.count
            a = hmac(secret, a)
            message.replaceSubrange(0..<previous, with: a)
        }
        return output
    }

    private static var digestBound: Int { 64 }
}
