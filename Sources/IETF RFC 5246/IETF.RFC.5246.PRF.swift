public import Binary
internal import CPU

public import struct Cardinal.Cardinal

extension IETF.RFC.`5246` {
    @frozen public struct PRF {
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
        unsafe CPU.Secret.mark(secret.span.bytes)
        let count = Int(clamping: count)
        var output: [Byte] = []
        output.reserveCapacity(count)
        var message: [Byte] = []
        message.reserveCapacity(Self.digestBound + head.count + tail.count)
        message.append(contentsOf: head)
        message.append(contentsOf: tail)
        var a: [Byte] = []
        defer {
            CPU.Secret.wipe(&a)
            CPU.Secret.wipe(&message)
        }
        while case let missing = count &- output.count, missing > 0 {
            let next = hmac(secret, a.isEmpty ? message : a)
            unsafe CPU.Secret.mark(next.span.bytes)
            CPU.Secret.wipe(&a)
            a = next
            message.removeAll(keepingCapacity: true)
            message.append(contentsOf: a)
            message.append(contentsOf: head)
            message.append(contentsOf: tail)
            var block = hmac(secret, message)
            unsafe CPU.Secret.mark(block.span.bytes)
            output.append(contentsOf: block.prefix(missing))
            CPU.Secret.wipe(&block)
        }
        return output
    }

    private static var digestBound: Int { 64 }
}
