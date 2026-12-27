import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.AddrSpec Tests` {
    typealias AddrSpec = IETF.RFC.`2822`.AddrSpec

    static let refused: [(String, AddrSpec.Error)] = [
        ("", .empty),
        ("a", .missingAtSign("a")),
        ("@b", .invalidLocalPart("")),
        ("a@", .invalidDomain("")),
        ("a@\u{E9}", .invalidDomain("\u{E9}")),
        ("\u{E9}@b", .invalidLocalPart("\u{E9}")),
        ("\"@b", .invalidLocalPart("\"")),
        (#""a"b"@b"#, .invalidLocalPart(#""a"b""#)),
        (#""a\"@b"#, .invalidLocalPart(#""a\""#)),
        ("\"\\\r\"@b", .invalidLocalPart("\"\\\r\"")),
        ("\"\\\n\"@b", .invalidLocalPart("\"\\\n\"")),
    ]

    @Test(arguments: refused)
    func `text that is no address is refused and named`(_ text: String, _ error: AddrSpec.Error) {
        #expect(throws: error) { try AddrSpec(ascii: [Byte](utf8: text)) }
        #expect(AddrSpec(rawValue: text) == nil)
    }

    @Test
    func `a constructed local part is checked like a read one`() throws {
        let domain = try AddrSpec.Domain("b")
        #expect(throws: AddrSpec.Error.invalidLocalPart("\"\\\r\"")) {
            try AddrSpec(localPart: "\"\\\r\"", domain: domain)
        }
        #expect(throws: AddrSpec.Error.invalidLocalPart("a b")) { try AddrSpec(localPart: "a b", domain: domain) }
    }

    @Test(arguments: UInt8(0)...127)
    func `a quoted local part takes each octet RFC 2822 names`(_ octet: UInt8) {
        let character = String(UnicodeScalar(octet))
        let isText = ![0, 10, 13].contains(octet)
        let isQText = isText && ![9, 32, 34, 92, 127].contains(octet)
        #expect((AddrSpec(rawValue: "\"\(character)\"@b") != nil) == isQText)
        #expect((AddrSpec(rawValue: "\"\\\(character)\"@b") != nil) == isText)
    }

    @Test(arguments: UInt8(0)...127)
    func `an unquoted local part takes letters, digits and nineteen symbols`(_ octet: UInt8) {
        let character = String(UnicodeScalar(octet))
        let atext = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!#$%&'*+-/=?^_`{|}~"
        #expect((AddrSpec(rawValue: "a\(character)a@b") != nil) == (atext.contains(character) || character == "."))
    }

    @Test
    func `a quoted local part may be empty`() throws {
        #expect(try #require(AddrSpec(rawValue: "\"\"@b")).localPart == "\"\"")
    }

    @Test
    func `the last at sign parts the local part from the domain`() throws {
        let address = try #require(AddrSpec(rawValue: #""a@b"@c.d"#))
        #expect(address.localPart == #""a@b""#)
        #expect(address.domain.value == "c.d")
        #expect(address.description == #""a@b"@c.d"#)
    }
}
