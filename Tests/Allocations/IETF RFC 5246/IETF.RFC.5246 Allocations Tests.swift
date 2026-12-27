#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Binary
    import IETF_RFC_5246
    import IETF_RFC_9846
    import Testing

    extension Allocations {
        @Test
        func `A label keeps its bytes, the one allocation of its initializer`() {
            let text = "a"
            Self.record("IETF.RFC.`5246`.PRF.Label.init(_:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`5246`.PRF.Label(text))
            }
        }

        @Test
        func `PRF output and the one buffer each HMAC input is written into`() {
            let bytes: [Byte] = [Byte(bitPattern: 1)]
            let prf = IETF.RFC.`5246`.PRF(hmac: { _, _ in bytes })
            let label = IETF.RFC.`5246`.PRF.Label.masterSecret
            Self.record("IETF.RFC.`5246`.PRF.expand(secret:seed:count:)", expected: 2) {
                Benchmark.consume(prf.expand(secret: bytes, seed: bytes, count: 1))
            }
            Self.record("IETF.RFC.`5246`.PRF.callAsFunction(secret:label:seed:count:)", expected: 2) {
                Benchmark.consume(prf.callAsFunction(secret: bytes, label: label, seed: bytes, count: 1))
            }
        }

        @Test
        func `A session secret is the PRF output, its one message buffer and the storage that wipes it`() {
            let bytes: [Byte] = [Byte(bitPattern: 1)]
            let prf = IETF.RFC.`5246`.PRF(hmac: { _, _ in bytes })
            let label = IETF.RFC.`5246`.PRF.Label.masterSecret
            Self.record("IETF.RFC.`5246`.MasterSecret.init(preMasterSecret:label:seed:prf:)", expected: 3) {
                Benchmark.consume(
                    IETF.RFC.`5246`.MasterSecret(preMasterSecret: bytes, label: label, seed: bytes, prf: prf)
                )
            }
        }

        @Test
        func `Verify data is the PRF output and its one message buffer`() {
            let bytes: [Byte] = [Byte(bitPattern: 1)]
            let prf = IETF.RFC.`5246`.PRF(hmac: { _, _ in bytes })
            let secret = IETF.RFC.`5246`.MasterSecret(
                preMasterSecret: bytes,
                label: .masterSecret,
                seed: bytes,
                prf: prf
            )
            Self.record(
                "IETF.RFC.`5246`.Handshake.Finished.init(sender:masterSecret:handshakeHash:prf:)",
                expected: 2
            ) {
                Benchmark.consume(
                    IETF.RFC.`5246`.Handshake.Finished(
                        sender: .client,
                        masterSecret: secret,
                        handshakeHash: bytes,
                        prf: prf
                    )
                )
            }
        }

        @Test
        func `A Finished message keeps its body, the one allocation of building it`() {
            let bytes: [Byte] = [Byte(bitPattern: 1)]
            let prf = IETF.RFC.`5246`.PRF(hmac: { _, _ in bytes })
            let secret = IETF.RFC.`5246`.MasterSecret(
                preMasterSecret: bytes,
                label: .masterSecret,
                seed: bytes,
                prf: prf
            )
            let finished = IETF.RFC.`5246`.Handshake.Finished(
                sender: .client,
                masterSecret: secret,
                handshakeHash: bytes,
                prf: prf
            )
            Self.record("IETF.RFC.`5246`.Handshake.Finished.message", expected: 1) {
                do { Benchmark.consume(try finished.message) } catch {}
            }
        }

        @Test
        func `Verify data is written into a buffer that has room without an allocation`() throws {
            let finished = try IETF.RFC.`5246`.Handshake.Finished(
                verifyData: [Byte](repeating: Byte(bitPattern: 1), count: 12)
            )
            var buffer: [Byte] = []
            buffer.reserveCapacity(12)
            Self.record("IETF.RFC.`5246`.Handshake.Finished.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                IETF.RFC.`5246`.Handshake.Finished.serialize(finished, into: &buffer)
                Benchmark.consume(buffer)
            }
        }
    }
#endif
