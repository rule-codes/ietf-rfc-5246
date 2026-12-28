public import Binary
internal import CPU

internal import struct Cardinal.Cardinal

extension IETF.RFC.`5246` {
    public struct KeyBlock: Sendable {
        private let storage: Storage

        init(_ bytes: [Byte], lengths: Lengths) {
            self.storage = Storage(bytes, lengths: lengths)
        }
    }
}

extension IETF.RFC.`5246`.KeyBlock {
    @safe
    private final class Storage: Sendable {
        // SAFETY: written only by `init` and by `deinit`, which runs once no other reference is left
        nonisolated(unsafe) private(set) var clientWriteMACKey: [Byte]

        // SAFETY: written only by `init` and by `deinit`, which runs once no other reference is left
        nonisolated(unsafe) private(set) var serverWriteMACKey: [Byte]

        // SAFETY: written only by `init` and by `deinit`, which runs once no other reference is left
        nonisolated(unsafe) private(set) var clientWriteKey: [Byte]

        // SAFETY: written only by `init` and by `deinit`, which runs once no other reference is left
        nonisolated(unsafe) private(set) var serverWriteKey: [Byte]

        // SAFETY: written only by `init` and by `deinit`, which runs once no other reference is left
        nonisolated(unsafe) private(set) var clientWriteIV: [Byte]

        // SAFETY: written only by `init` and by `deinit`, which runs once no other reference is left
        nonisolated(unsafe) private(set) var serverWriteIV: [Byte]

        init(_ bytes: [Byte], lengths: Lengths) {
            unsafe CPU.Secret.mark(bytes.span.bytes)
            var rest = bytes[...]
            func next(_ length: Cardinal) -> [Byte] {
                defer { rest = rest.dropFirst(length) }
                return Array(rest.prefix(length))
            }
            unsafe self.clientWriteMACKey = next(lengths.macKey)
            unsafe self.serverWriteMACKey = next(lengths.macKey)
            unsafe self.clientWriteKey = next(lengths.key)
            unsafe self.serverWriteKey = next(lengths.key)
            unsafe self.clientWriteIV = next(lengths.iv)
            unsafe self.serverWriteIV = next(lengths.iv)
        }

        deinit {
            unsafe CPU.Secret.wipe(&clientWriteMACKey)
            unsafe CPU.Secret.wipe(&serverWriteMACKey)
            unsafe CPU.Secret.wipe(&clientWriteKey)
            unsafe CPU.Secret.wipe(&serverWriteKey)
            unsafe CPU.Secret.wipe(&clientWriteIV)
            unsafe CPU.Secret.wipe(&serverWriteIV)
        }
    }

    public var clientWriteMACKey: [Byte] { unsafe storage.clientWriteMACKey }

    public var serverWriteMACKey: [Byte] { unsafe storage.serverWriteMACKey }

    public var clientWriteKey: [Byte] { unsafe storage.clientWriteKey }

    public var serverWriteKey: [Byte] { unsafe storage.serverWriteKey }

    public var clientWriteIV: [Byte] { unsafe storage.clientWriteIV }

    public var serverWriteIV: [Byte] { unsafe storage.serverWriteIV }
}

extension IETF.RFC.`5246`.KeyBlock: Swift.Hashable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        let left = [lhs.clientWriteMACKey, lhs.serverWriteMACKey, lhs.clientWriteKey, lhs.serverWriteKey, lhs.clientWriteIV, lhs.serverWriteIV]
        let right = [rhs.clientWriteMACKey, rhs.serverWriteMACKey, rhs.clientWriteKey, rhs.serverWriteKey, rhs.clientWriteIV, rhs.serverWriteIV]
        var difference: UInt8 = 0
        for (left, right) in zip(left, right) {
            guard left.count == right.count else { return false }
            unsafe CPU.Secret.mark(left.span.bytes)
            unsafe CPU.Secret.mark(right.span.bytes)
            for index in left.indices {
                difference |= left[index].underlying ^ right[index].underlying
            }
        }
        return CPU.Secret.release(difference) == 0
    }

    public func hash(into hasher: inout Swift.Hasher) {
        hasher.combine(clientWriteMACKey)
        hasher.combine(serverWriteMACKey)
        hasher.combine(clientWriteKey)
        hasher.combine(serverWriteKey)
        hasher.combine(clientWriteIV)
        hasher.combine(serverWriteIV)
    }
}
