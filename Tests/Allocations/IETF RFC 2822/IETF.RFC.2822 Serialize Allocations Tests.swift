#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII
    import Benchmark
    import Byte
    import IETF_RFC_2822
    import Testing

    extension Allocations {
        @Test
        func `a timestamp serializes into an empty byte buffer with one growth`() throws {
            let timestamp = try IETF.RFC.`2822`.Timestamp(secondsSinceEpoch: 0)
            Self.record(
                "IETF.RFC.`2822`.Timestamp.serialize(_: IETF.RFC.`2822`.Timestamp, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection",
                expected: 1
            ) {
                var buffer: [Byte] = []
                IETF.RFC.`2822`.Timestamp.serialize(timestamp, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `a timestamp serializes into an empty ASCII buffer with one growth`() throws {
            let timestamp = try IETF.RFC.`2822`.Timestamp(secondsSinceEpoch: 0)
            Self.record(
                "IETF.RFC.`2822`.Timestamp.serialize(_: IETF.RFC.`2822`.Timestamp, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection",
                expected: 1
            ) {
                var buffer: [ASCII.Code] = []
                IETF.RFC.`2822`.Timestamp.serialize(timestamp, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `a received field serializes into an empty buffer with one growth`() throws {
            let timestamp = try IETF.RFC.`2822`.Timestamp(secondsSinceEpoch: 0)
            Self.record("IETF.RFC.`2822`.Message.Received.serialize(_:into:)", expected: 1) {
                var buffer: [Byte] = []
                IETF.RFC.`2822`.Message.Received.serialize(
                    IETF.RFC.`2822`.Message.Received(
                        tokens: [],
                        timestamp: timestamp
                    ),
                    into: &buffer
                )
                Benchmark.consume(buffer)
            }
        }
    }
#endif
