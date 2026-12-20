#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Collection
    import Foundation
    import IETF_RFC_2822
    import Testing

    private enum Values {
        nonisolated(unsafe) static let encoder = JSONEncoder()
        nonisolated(unsafe) static let decoder = JSONDecoder()
        nonisolated(unsafe) static let kindData = try! JSONEncoder().encode(address.kind)
        nonisolated(unsafe) static let bodyData = try! JSONEncoder().encode(body)
        static func warm() {
            _ = (encoder, decoder, kindData, bodyData)
            _ = (domain, addrSpec, mailbox, address, timestamp, messageID, pair, received)
            _ = (resent, fields, message, body, path, slice)
        }
        nonisolated(unsafe) static let slice = Collection.Slice.Bounded<UInt8>([97])
        // WHY: built once and never mutated, so the counted calls only read them.
        nonisolated(unsafe) static let domain = try! IETF.RFC.`2822`.AddrSpec.Domain("example.com")
        nonisolated(unsafe) static let addrSpec = IETF.RFC.`2822`.AddrSpec(rawValue: "a@example.com")!
        nonisolated(unsafe) static let mailbox = IETF.RFC.`2822`.Mailbox(rawValue: "a@example.com")!
        nonisolated(unsafe) static let address = try! IETF.RFC.`2822`.Address(.mailbox(mailbox))
        nonisolated(unsafe) static let timestamp = IETF.RFC.`2822`.Timestamp(secondsSinceEpoch: 0)
        nonisolated(unsafe) static let messageID = try! IETF.RFC.`2822`.Message.ID(idLeft: "a", idRight: "example.com")
        nonisolated(unsafe) static let pair = try! IETF.RFC.`2822`.Message.Received.NameValuePair(name: "by", value: "example.com")
        nonisolated(unsafe) static let received = IETF.RFC.`2822`.Message.Received(tokens: [pair], timestamp: timestamp)
        nonisolated(unsafe) static let resent = IETF.RFC.`2822`.Message.ResentBlock(timestamp: timestamp, from: [mailbox])
        nonisolated(unsafe) static let fields = try! IETF.RFC.`2822`.Fields(originationDate: timestamp, from: [mailbox])
        nonisolated(unsafe) static let message = IETF.RFC.`2822`.Message(fields: fields, body: "a")
        nonisolated(unsafe) static let body = IETF.RFC.`2822`.Message.Body("a")
        nonisolated(unsafe) static let path = IETF.RFC.`2822`.Message.Path(addrSpec: addrSpec)
    }

    extension Allocations {
        @Test
        func `IETF.RFC.2822.AddrSpec.serialize(_: IETF.RFC.2822.AddrSpec, into: inout Buffer) is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.AddrSpec.serialize(_: IETF.RFC.`2822`.AddrSpec, into: inout Buffer)", expected: 1) {
                var buffer: [Byte] = []
                IETF.RFC.`2822`.AddrSpec.serialize(Values.addrSpec, into: &buffer)
                Benchmark.consume(buffer)
            }
        }
        @Test
        func `IETF.RFC.2822.AddrSpec.rawValue is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.AddrSpec.rawValue", expected: 1) {
                Benchmark.consume(Values.addrSpec.rawValue)
            }
        }
        @Test
        func `IETF.RFC.2822.AddrSpec.description is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.AddrSpec.description", expected: 1) {
                Benchmark.consume(Values.addrSpec.description)
            }
        }
        @Test
        func `String of AddrSpec is counted`() {
            Values.warm()
            Self.record("String.init(_: IETF.RFC.`2822`.AddrSpec, as: Encoding.Type)", expected: 2) {
                Benchmark.consume(String(Values.addrSpec, as: UTF8.self))
            }
        }
        @Test
        func `IETF.RFC.2822.Address.serialize(_: IETF.RFC.2822.Address, into: inout Buffer) is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Address.serialize(_: IETF.RFC.`2822`.Address, into: inout Buffer)", expected: 1) {
                var buffer: [Byte] = []
                IETF.RFC.`2822`.Address.serialize(Values.address, into: &buffer)
                Benchmark.consume(buffer)
            }
        }
        @Test
        func `IETF.RFC.2822.Address.rawValue is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Address.rawValue", expected: 1) {
                Benchmark.consume(Values.address.rawValue)
            }
        }
        @Test
        func `IETF.RFC.2822.Address.description is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Address.description", expected: 1) {
                Benchmark.consume(Values.address.description)
            }
        }
        @Test
        func `String of Address is counted`() {
            Values.warm()
            Self.record("String.init(_: IETF.RFC.`2822`.Address, as: Encoding.Type)", expected: 2) {
                Benchmark.consume(String(Values.address, as: UTF8.self))
            }
        }
        @Test
        func `IETF.RFC.2822.Fields.serialize(_: IETF.RFC.2822.Fields, into: inout Buffer) is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Fields.serialize(_: IETF.RFC.`2822`.Fields, into: inout Buffer)", expected: 3) {
                var buffer: [Byte] = []
                IETF.RFC.`2822`.Fields.serialize(Values.fields, into: &buffer)
                Benchmark.consume(buffer)
            }
        }
        @Test
        func `IETF.RFC.2822.Fields.rawValue is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Fields.rawValue", expected: 5) {
                Benchmark.consume(Values.fields.rawValue)
            }
        }
        @Test
        func `IETF.RFC.2822.Fields.description is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Fields.description", expected: 5) {
                Benchmark.consume(Values.fields.description)
            }
        }
        @Test
        func `String of Fields is counted`() {
            Values.warm()
            Self.record("String.init(_: IETF.RFC.`2822`.Fields, as: Encoding.Type)", expected: 5) {
                Benchmark.consume(String(Values.fields, as: UTF8.self))
            }
        }
        @Test
        func `IETF.RFC.2822.Mailbox.serialize(_: IETF.RFC.2822.Mailbox, into: inout Buffer) is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Mailbox.serialize(_: IETF.RFC.`2822`.Mailbox, into: inout Buffer)", expected: 1) {
                var buffer: [Byte] = []
                IETF.RFC.`2822`.Mailbox.serialize(Values.mailbox, into: &buffer)
                Benchmark.consume(buffer)
            }
        }
        @Test
        func `IETF.RFC.2822.Mailbox.rawValue is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Mailbox.rawValue", expected: 1) {
                Benchmark.consume(Values.mailbox.rawValue)
            }
        }
        @Test
        func `IETF.RFC.2822.Mailbox.description is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Mailbox.description", expected: 1) {
                Benchmark.consume(Values.mailbox.description)
            }
        }
        @Test
        func `String of Mailbox is counted`() {
            Values.warm()
            Self.record("String.init(_: IETF.RFC.`2822`.Mailbox, as: Encoding.Type)", expected: 2) {
                Benchmark.consume(String(Values.mailbox, as: UTF8.self))
            }
        }
        @Test
        func `IETF.RFC.2822.Message.serialize(_: IETF.RFC.2822.Message, into: inout Buffer) is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.serialize(_:into:)", expected: 3) {
                var buffer: [Byte] = []
                IETF.RFC.`2822`.Message.serialize(Values.message, into: &buffer)
                Benchmark.consume(buffer)
            }
        }
        @Test
        func `IETF.RFC.2822.Message.rawValue is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.rawValue", expected: 5) {
                Benchmark.consume(Values.message.rawValue)
            }
        }
        @Test
        func `IETF.RFC.2822.Message.description is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.description", expected: 5) {
                Benchmark.consume(Values.message.description)
            }
        }
        @Test
        func `String of Message is counted`() {
            Values.warm()
            Self.record("String.init(_: IETF.RFC.`2822`.Message, as: Encoding.Type)", expected: 5) {
                Benchmark.consume(String(Values.message, as: UTF8.self))
            }
        }
        @Test
        func `IETF.RFC.2822.Message.ID.serialize(_: IETF.RFC.2822.Message.ID, into: inout Buffer) is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.ID.serialize(_: IETF.RFC.`2822`.Message.ID, into: inout Buffer)", expected: 1) {
                var buffer: [Byte] = []
                IETF.RFC.`2822`.Message.ID.serialize(Values.messageID, into: &buffer)
                Benchmark.consume(buffer)
            }
        }
        @Test
        func `IETF.RFC.2822.Message.ID.rawValue is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.ID.rawValue", expected: 1) {
                Benchmark.consume(Values.messageID.rawValue)
            }
        }
        @Test
        func `IETF.RFC.2822.Message.ID.description is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.ID.description", expected: 1) {
                Benchmark.consume(Values.messageID.description)
            }
        }
        @Test
        func `String of Message.ID is counted`() {
            Values.warm()
            Self.record("String.init(_: IETF.RFC.`2822`.Message.ID, as: Encoding.Type)", expected: 2) {
                Benchmark.consume(String(Values.messageID, as: UTF8.self))
            }
        }
        @Test
        func `IETF.RFC.2822.Message.Received.serialize(_: IETF.RFC.2822.Message.Received, into: inout Buffer) is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.Received.serialize(_: IETF.RFC.`2822`.Message.Received, into: inout Buffer)", expected: 2) {
                var buffer: [Byte] = []
                IETF.RFC.`2822`.Message.Received.serialize(Values.received, into: &buffer)
                Benchmark.consume(buffer)
            }
        }
        @Test
        func `IETF.RFC.2822.Message.Received.rawValue is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.Received.rawValue", expected: 1) {
                Benchmark.consume(Values.received.rawValue)
            }
        }
        @Test
        func `IETF.RFC.2822.Message.Received.description is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.Received.description", expected: 1) {
                Benchmark.consume(Values.received.description)
            }
        }
        @Test
        func `String of Message.Received is counted`() {
            Values.warm()
            Self.record("String.init(_: IETF.RFC.`2822`.Message.Received, as: Encoding.Type)", expected: 4) {
                Benchmark.consume(String(Values.received, as: UTF8.self))
            }
        }
        @Test
        func `IETF.RFC.2822.Message.Received.NameValuePair.serialize(_: IETF.RFC.2822.Message.Received.NameValuePair, into: inout Buffer) is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.Received.NameValuePair.serialize(_: IETF.RFC.`2822`.Message.Received.NameValuePair, into: inout Buffer)", expected: 1) {
                var buffer: [Byte] = []
                IETF.RFC.`2822`.Message.Received.NameValuePair.serialize(Values.pair, into: &buffer)
                Benchmark.consume(buffer)
            }
        }
        @Test
        func `IETF.RFC.2822.Message.Received.NameValuePair.rawValue is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.Received.NameValuePair.rawValue", expected: 1) {
                Benchmark.consume(Values.pair.rawValue)
            }
        }
        @Test
        func `IETF.RFC.2822.Message.Received.NameValuePair.description is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.Received.NameValuePair.description", expected: 1) {
                Benchmark.consume(Values.pair.description)
            }
        }
        @Test
        func `String of Message.Received.NameValuePair is counted`() {
            Values.warm()
            Self.record("String.init(_: IETF.RFC.`2822`.Message.Received.NameValuePair, as: Encoding.Type)", expected: 2) {
                Benchmark.consume(String(Values.pair, as: UTF8.self))
            }
        }
        @Test
        func `IETF.RFC.2822.Message.ResentBlock.serialize(_: IETF.RFC.2822.Message.ResentBlock, into: inout Buffer) is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.ResentBlock.serialize(_: IETF.RFC.`2822`.Message.ResentBlock, into: inout Buffer)", expected: 4) {
                var buffer: [Byte] = []
                IETF.RFC.`2822`.Message.ResentBlock.serialize(Values.resent, into: &buffer)
                Benchmark.consume(buffer)
            }
        }
        @Test
        func `IETF.RFC.2822.Message.ResentBlock.rawValue is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.ResentBlock.rawValue", expected: 10) {
                Benchmark.consume(Values.resent.rawValue)
            }
        }
        @Test
        func `IETF.RFC.2822.Message.ResentBlock.description is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.ResentBlock.description", expected: 10) {
                Benchmark.consume(Values.resent.description)
            }
        }

        @Test
        func `Timestamp String is counted`() {
            Values.warm()
            Self.record("String.init(_: IETF.RFC.`2822`.Timestamp, as: Encoding.Type)", expected: 3) { Benchmark.consume(String(Values.timestamp, as: UTF8.self)) }
        }

        @Test
        func `Message.Path String is counted`() {
            Values.warm()
            Self.record("String.init(_: IETF.RFC.`2822`.Message.Path, as: Encoding.Type)", expected: 3) { Benchmark.consume(String(Values.path, as: UTF8.self)) }
        }

        @Test
        func `AddrSpec init of parts is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.AddrSpec.init(localPart:domain:)", expected: 2) {
                do { Benchmark.consume(try IETF.RFC.`2822`.AddrSpec(localPart: "a", domain: Values.domain)) } catch {}
            }
        }

        @Test
        func `Address init of a kind is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Address.init(_:)", expected: 0) {
                do { Benchmark.consume(try IETF.RFC.`2822`.Address(.mailbox(Values.mailbox))) } catch {}
            }
        }

        @Test
        func `Mailbox init of parts is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Mailbox.init(displayName:emailAddress:)", expected: 0) {
                do { Benchmark.consume(try IETF.RFC.`2822`.Mailbox(displayName: nil, emailAddress: Values.addrSpec)) } catch {}
            }
        }

        @Test
        func `Received init of parts is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.Received.init(tokens:timestamp:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`2822`.Message.Received(tokens: Values.received.tokens, timestamp: Values.timestamp))
            }
        }

        @Test
        func `ResentBlock init of parts is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.ResentBlock.init(timestamp:from:sender:to:cc:bcc:messageID:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`2822`.Message.ResentBlock(timestamp: Values.timestamp, from: Values.resent.from))
            }
        }

        @Test
        func `Fields init of parts is counted`() {
            Values.warm()
            Self.record(
                "IETF.RFC.`2822`.Fields.init(originationDate:from:sender:replyTo:to:cc:bcc:messageID:inReplyTo:references:subject:comments:keywords:receivedFields:returnPath:resentFields:)",
                expected: 0
            ) {
                do { Benchmark.consume(try IETF.RFC.`2822`.Fields(originationDate: Values.timestamp, from: Values.fields.from)) } catch {}
            }
        }

        @Test
        func `Message init of a body is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.init(fields: Fields, body: Body?)", expected: 0) {
                Benchmark.consume(IETF.RFC.`2822`.Message(fields: Values.fields, body: Values.body))
            }
        }

        @Test
        func `Message init of a string is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.init(fields: IETF.RFC.`2822`.Fields, body: String?)", expected: 1) {
                Benchmark.consume(IETF.RFC.`2822`.Message(fields: Values.fields, body: "a"))
            }
        }

        @Test
        func `Timestamp init with seconds is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Timestamp.init(dayOfWeek:day:month:year:hour:minute:second:zone:)", expected: 0) {
                do { Benchmark.consume(try IETF.RFC.`2822`.Timestamp(day: 1, month: .january, year: 2020, hour: 0, minute: 0, second: 0)) } catch {}
            }
        }

        @Test
        func `Timestamp init without seconds is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Timestamp.init(dayOfWeek:day:month:year:hour:minute:zone:)", expected: 0) {
                do { Benchmark.consume(try IETF.RFC.`2822`.Timestamp(day: 1, month: .january, year: 2020, hour: 0, minute: 0)) } catch {}
            }
        }

        @Test
        func `AddrSpec.Parse is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.AddrSpec.Parse.init()", expected: 0) {
                Benchmark.consume(IETF.RFC.`2822`.AddrSpec.Parse<Collection.Slice.Bounded<UInt8>>())
            }
        }

        @Test
        func `AddrSpec.Parse.Output init is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.AddrSpec.Parse.Output.init(localPart:domain:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`2822`.AddrSpec.Parse<Collection.Slice.Bounded<UInt8>>.Output(localPart: Values.slice, domain: Values.slice))
            }
        }

        @Test
        func `AddrSpec.Parse.parse is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.AddrSpec.Parse.parse(_:)", expected: 0) {
                var input = Values.slice
                do { Benchmark.consume(try IETF.RFC.`2822`.AddrSpec.Parse<Collection.Slice.Bounded<UInt8>>().parse(&input)) } catch {}
            }
        }

        @Test
        func `Mailbox.Parse is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Mailbox.Parse.init()", expected: 0) {
                Benchmark.consume(IETF.RFC.`2822`.Mailbox.Parse<Collection.Slice.Bounded<UInt8>>())
            }
        }

        @Test
        func `Mailbox.Parse.Output init is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Mailbox.Parse.Output.init(displayName:localPart:domain:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`2822`.Mailbox.Parse<Collection.Slice.Bounded<UInt8>>.Output(displayName: nil, localPart: Values.slice, domain: Values.slice))
            }
        }

        @Test
        func `Mailbox.Parse.parse is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Mailbox.Parse.parse(_:)", expected: 0) {
                var input = Values.slice
                do { Benchmark.consume(try IETF.RFC.`2822`.Mailbox.Parse<Collection.Slice.Bounded<UInt8>>().parse(&input)) } catch {}
            }
        }
        @Test
        func `AddrSpec hash is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.AddrSpec.hash(into:)", expected: 0) {
                var hasher = Hasher()
                Values.addrSpec.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }

        @Test
        func `AddrSpec equality is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.AddrSpec.==(_:_:)", expected: 0) {
                Benchmark.consume(Values.addrSpec == Values.addrSpec)
            }
        }

        @Test
        func `AddrSpec.Domain hash is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.AddrSpec.Domain.hash(into:)", expected: 0) {
                var hasher = Hasher()
                Values.domain.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }

        @Test
        func `AddrSpec.Domain equality is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.AddrSpec.Domain.==(_:_:)", expected: 0) {
                Benchmark.consume(Values.domain == Values.domain)
            }
        }

        @Test
        func `Message.ID hash is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.ID.hash(into:)", expected: 0) {
                var hasher = Hasher()
                Values.messageID.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }

        @Test
        func `Message.ID equality is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.ID.==(_:_:)", expected: 0) {
                Benchmark.consume(Values.messageID == Values.messageID)
            }
        }

        @Test
        func `Domain rawValue is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.AddrSpec.Domain.rawValue", expected: 1) {
                Benchmark.consume(Values.domain.rawValue)
            }
        }

        @Test
        func `Domain description is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.AddrSpec.Domain.description", expected: 1) {
                Benchmark.consume(Values.domain.description)
            }
        }

        @Test
        func `Message.Body String is counted`() {
            Values.warm()
            Self.record("String.init(_: IETF.RFC.`2822`.Message.Body, as: Encoding.Type)", expected: 2) {
                Benchmark.consume(String(Values.body, as: UTF8.self))
            }
        }
        @Test
        func `Message.Body encode is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.Body.encode(to:)", expected: 5) {
                do { Benchmark.consume(try Values.encoder.encode(Values.body)) } catch {}
            }
        }

        @Test
        func `Message.Body decode is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Message.Body.init(from:)", expected: 6) {
                do { Benchmark.consume(try Values.decoder.decode(IETF.RFC.`2822`.Message.Body.self, from: Values.bodyData)) } catch {}
            }
        }

        @Test
        func `Address.Kind decode is counted`() {
            Values.warm()
            Self.record("IETF.RFC.`2822`.Address.Kind.init(from:)", expected: 21) {
                do { Benchmark.consume(try Values.decoder.decode(IETF.RFC.`2822`.Address.Kind.self, from: Values.kindData)) } catch {}
            }
        }
    }
#endif
