import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Message Tests` {
    typealias Message = IETF.RFC.`2822`.Message

    static let fields = "Date: 01 Jan 2024 10:00:00 +0000\r\nFrom: a@b\r\n"

    @Test
    func `a message is its fields, an empty line and its body`() throws {
        let text = Self.fields + "\r\n\u{E9}\r\n\r\nend"
        let message = try Message(binary: [Byte](utf8: text))
        #expect(message.body?.description == "\u{E9}\r\n\r\nend")
        #expect(message.description == text)
        #expect(Message(rawValue: message.rawValue) == message)
    }

    @Test(arguments: ["\n", "\nbody"])
    func `lines may end in a bare line feed`(_ rest: String) throws {
        let message = try Message(binary: [Byte](utf8: "Date: 1 Jan 2024 10:00 +0000\nFrom: a@b\n" + rest))
        #expect(message.fields.description == Self.fields)
        #expect(message.body?.description == (rest == "\n" ? nil : "body"))
    }

    @Test
    func `text whose fields cannot be read is refused and named`() {
        #expect(throws: Message.Error.empty) { try Message(binary: []) }
        #expect(throws: Message.Error.invalidFields(.missingRequiredField("Date"))) { try Message(binary: [Byte](utf8: "x")) }
        #expect(Message(rawValue: "x") == nil)
    }
}
