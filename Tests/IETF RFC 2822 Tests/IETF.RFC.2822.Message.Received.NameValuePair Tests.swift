import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Message.Received.NameValuePair Tests` {
    typealias NameValuePair = IETF.RFC.`2822`.Message.Received.NameValuePair

    @Test(arguments: ["", "a b", "a\tb", "a;", "a\r\nBcc:", "a\u{0}", "a\u{7F}"])
    func `a name that could leave its place in the field is refused`(_ name: String) {
        #expect(throws: NameValuePair.Error.invalidName(name)) { try NameValuePair(name: name, value: "b") }
    }

    @Test(arguments: ["a\r\nBcc: x@example.com", "a\r", "a\n", "a\tb", "a\u{0}", "a\u{7F}"])
    func `a value that holds a control character is refused`(_ value: String) {
        #expect(throws: NameValuePair.Error.invalidValue(value)) { try NameValuePair(name: "by", value: value) }
    }

    @Test
    func `a value may hold blanks and semicolons`() throws {
        #expect(try NameValuePair(name: "by", value: "a; b").value == "a; b")
    }

    @Test(arguments: [
        ("by a\r\nBcc:", NameValuePair.Error.invalidValue("a\r\nBcc:")),
        ("b;y a", NameValuePair.Error.invalidName("b;y")),
        ("b\ny a", NameValuePair.Error.invalidName("b\ny")),
    ])
    func `text is checked as name and value are`(_ text: String, _ error: NameValuePair.Error) {
        #expect(throws: error) { try NameValuePair(ascii: [Byte](utf8: text)) }
        #expect(NameValuePair(rawValue: text) == nil)
    }
}
