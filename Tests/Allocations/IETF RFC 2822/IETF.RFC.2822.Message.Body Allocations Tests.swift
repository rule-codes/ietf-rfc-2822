#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_2822
    import Testing

    extension Allocations {
        @Test
        func `Message.Body keeps its text as one byte array`() {
            Self.record("IETF.RFC.`2822`.Message.Body.init(_: String)", expected: 1) {
                Benchmark.consume(IETF.RFC.`2822`.Message.Body("a"))
            }
        }

        @Test
        func `Message.Body from a raw value keeps one byte array`() {
            Self.record("IETF.RFC.`2822`.Message.Body.init(rawValue:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`2822`.Message.Body(rawValue: "a"))
            }
        }

        @Test
        func `Message.Body from a literal keeps one byte array`() {
            Self.record("IETF.RFC.`2822`.Message.Body.init(stringLiteral:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`2822`.Message.Body(stringLiteral: "a"))
            }
        }
    }
#endif
