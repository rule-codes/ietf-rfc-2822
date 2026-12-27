#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_2822
    import Testing

    extension Allocations {
        @Test
        func `AddrSpec.init(ascii:) of a one-character input`() {
            let input = [Byte(bitPattern: 1)]
            Self.record("IETF.RFC.`2822`.AddrSpec.init(ascii:)", expected: 4) { do { Benchmark.consume(try IETF.RFC.`2822`.AddrSpec(ascii: input)) } catch {} }
        }

        @Test
        func `AddrSpec.init(rawValue:) of a one-character input`() {
            Self.record("IETF.RFC.`2822`.AddrSpec.init(rawValue:)", expected: 1) { Benchmark.consume(IETF.RFC.`2822`.AddrSpec(rawValue: "a")) }
        }

        @Test
        func `Address.init(ascii:) of a one-character input`() {
            let input = [Byte(bitPattern: 1)]
            Self.record("IETF.RFC.`2822`.Address.init(ascii:)", expected: 8) { do { Benchmark.consume(try IETF.RFC.`2822`.Address(ascii: input)) } catch {} }
        }

        @Test
        func `Address.init(rawValue:) of a one-character input`() {
            Self.record("IETF.RFC.`2822`.Address.init(rawValue:)", expected: 3) { Benchmark.consume(IETF.RFC.`2822`.Address(rawValue: "a")) }
        }

        @Test
        func `Fields.init(ascii:) of a one-character input`() {
            let input = [Byte(bitPattern: 1)]
            Self.record("IETF.RFC.`2822`.Fields.init(ascii:)", expected: 5) { do { Benchmark.consume(try IETF.RFC.`2822`.Fields(ascii: input)) } catch {} }
        }

        @Test
        func `Fields.init(rawValue:) of a one-character input`() {
            Self.record("IETF.RFC.`2822`.Fields.init(rawValue:)", expected: 4) { Benchmark.consume(IETF.RFC.`2822`.Fields(rawValue: "a")) }
        }

        @Test
        func `Mailbox.init(ascii:) of a one-character input`() {
            let input = [Byte(bitPattern: 1)]
            Self.record("IETF.RFC.`2822`.Mailbox.init(ascii:)", expected: 6) { do { Benchmark.consume(try IETF.RFC.`2822`.Mailbox(ascii: input)) } catch {} }
        }

        @Test
        func `Mailbox.init(rawValue:) of a one-character input`() {
            Self.record("IETF.RFC.`2822`.Mailbox.init(rawValue:)", expected: 2) { Benchmark.consume(IETF.RFC.`2822`.Mailbox(rawValue: "a")) }
        }

        @Test
        func `Message.ID.init(ascii:) of a one-character input`() {
            let input = [Byte(bitPattern: 1)]
            Self.record("IETF.RFC.`2822`.Message.ID.init(ascii:)", expected: 4) { do { Benchmark.consume(try IETF.RFC.`2822`.Message.ID(ascii: input)) } catch {} }
        }

        @Test
        func `Message.ID.init(rawValue:) of a one-character input`() {
            Self.record("IETF.RFC.`2822`.Message.ID.init(rawValue:)", expected: 2) { Benchmark.consume(IETF.RFC.`2822`.Message.ID(rawValue: "a")) }
        }

        @Test
        func `Message.Path.init(ascii:) of a one-character input`() {
            let input = [Byte(bitPattern: 1)]
            Self.record("IETF.RFC.`2822`.Message.Path.init(ascii:)", expected: 4) { do { Benchmark.consume(try IETF.RFC.`2822`.Message.Path(ascii: input)) } catch {} }
        }

        @Test
        func `Message.Path.init(rawValue:) of a one-character input`() {
            Self.record("IETF.RFC.`2822`.Message.Path.init(rawValue:)", expected: 2) { Benchmark.consume(IETF.RFC.`2822`.Message.Path(rawValue: "a")) }
        }

        @Test
        func `Message.Received.NameValuePair.init(ascii:) of a one-character input`() {
            let input = [Byte(bitPattern: 1)]
            Self.record("IETF.RFC.`2822`.Message.Received.NameValuePair.init(ascii:)", expected: 2) {
                do { Benchmark.consume(try IETF.RFC.`2822`.Message.Received.NameValuePair(ascii: input)) } catch {}
            }
        }

        @Test
        func `Message.Received.NameValuePair.init(rawValue:) of a one-character input`() {
            Self.record("IETF.RFC.`2822`.Message.Received.NameValuePair.init(rawValue:)", expected: 1) { Benchmark.consume(IETF.RFC.`2822`.Message.Received.NameValuePair(rawValue: "a")) }
        }

        @Test
        func `Message.Received.init(ascii:) of a one-character input`() {
            let input = [Byte(bitPattern: 1)]
            Self.record("IETF.RFC.`2822`.Message.Received.init(ascii:)", expected: 4) {
                do { Benchmark.consume(try IETF.RFC.`2822`.Message.Received(ascii: input)) } catch {}
            }
        }

        @Test
        func `Message.Received.init(rawValue:) of a one-character input`() {
            Self.record("IETF.RFC.`2822`.Message.Received.init(rawValue:)", expected: 2) { Benchmark.consume(IETF.RFC.`2822`.Message.Received(rawValue: "a")) }
        }

        @Test
        func `Message.ResentBlock.init(ascii:) of a one-character input`() {
            let input = [Byte(bitPattern: 1)]
            Self.record("IETF.RFC.`2822`.Message.ResentBlock.init(ascii:)", expected: 4) {
                do { Benchmark.consume(try IETF.RFC.`2822`.Message.ResentBlock(ascii: input)) } catch {}
            }
        }

        @Test
        func `Message.ResentBlock.init(rawValue:) of a one-character input`() {
            Self.record("IETF.RFC.`2822`.Message.ResentBlock.init(rawValue:)", expected: 3) { Benchmark.consume(IETF.RFC.`2822`.Message.ResentBlock(rawValue: "a")) }
        }

        @Test
        func `Message.init(binary:) of a one-character input`() {
            let input = [Byte(bitPattern: 1)]
            Self.record("IETF.RFC.`2822`.Message.init(binary:)", expected: 5) { do { Benchmark.consume(try IETF.RFC.`2822`.Message(binary: input)) } catch {} }
        }

        @Test
        func `Message.init(rawValue:) of a one-character input`() {
            Self.record("IETF.RFC.`2822`.Message.init(rawValue:)", expected: 6) { Benchmark.consume(IETF.RFC.`2822`.Message(rawValue: "a")) }
        }

        @Test
        func `Timestamp.init(ascii:) of a one-character input`() {
            let input = [Byte(bitPattern: 1)]
            Self.record("IETF.RFC.`2822`.Timestamp.init(ascii:)", expected: 4) { do { Benchmark.consume(try IETF.RFC.`2822`.Timestamp(ascii: input)) } catch {} }
        }

        @Test
        func `Timestamp.init(rawValue:) of a one-character input`() {
            Self.record("IETF.RFC.`2822`.Timestamp.init(rawValue:)", expected: 3) { Benchmark.consume(IETF.RFC.`2822`.Timestamp(rawValue: "a")) }
        }
    }
#endif
