#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_2822
    import Testing

    extension Allocations {
        @Test
        func `a timestamp serializes into an empty buffer with one growth`() {
            Self.record("IETF.RFC.`2822`.Timestamp.serialize(_: IETF.RFC.`2822`.Timestamp, into: inout Buffer)", expected: 1) {
                var buffer: [Byte] = []
                IETF.RFC.`2822`.Timestamp.serialize(IETF.RFC.`2822`.Timestamp(secondsSinceEpoch: 0), into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `a received field serializes into an empty buffer with one growth`() {
            Self.record("IETF.RFC.`2822`.Message.Received.serialize(_:into:)", expected: 1) {
                var buffer: [Byte] = []
                IETF.RFC.`2822`.Message.Received.serialize(
                    IETF.RFC.`2822`.Message.Received(
                        tokens: [],
                        timestamp: IETF.RFC.`2822`.Timestamp(secondsSinceEpoch: 0)
                    ),
                    into: &buffer
                )
                Benchmark.consume(buffer)
            }
        }
    }
#endif
