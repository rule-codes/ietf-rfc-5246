public import Binary
internal import CPU
public import IETF_RFC_2104

public import struct Cardinal.Cardinal

extension IETF.RFC.`5246` {
    @frozen public struct PRF: Hashable {
        public let hmac: IETF.RFC.`2104`.HMAC

        public init(_ hash: IETF.RFC.`2104`.Hash) {
            self.hmac = IETF.RFC.`2104`.HMAC(hash)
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
        var key = secret.map(\.underlying)
        var message: [UInt8] = []
        message.reserveCapacity(hmac.hash.outputLength + head.count + tail.count)
        message += head.lazy.map(\.underlying)
        message += tail.lazy.map(\.underlying)
        var a: [UInt8] = []
        defer {
            CPU.Secret.wipe(&key)
            CPU.Secret.wipe(&a)
            CPU.Secret.wipe(&message)
        }
        while case let missing = count &- output.count, missing > 0 {
            let next = hmac.code(for: a.isEmpty ? message : a, key: key)
            CPU.Secret.mark(next.span.bytes)
            CPU.Secret.wipe(&a)
            a = next
            message.removeAll(keepingCapacity: true)
            message += a
            message += head.lazy.map(\.underlying)
            message += tail.lazy.map(\.underlying)
            var block = hmac.code(for: message, key: key)
            CPU.Secret.mark(block.span.bytes)
            output += block.prefix(missing).lazy.map(Byte.init(bitPattern:))
            CPU.Secret.wipe(&block)
        }
        return output
    }
}
