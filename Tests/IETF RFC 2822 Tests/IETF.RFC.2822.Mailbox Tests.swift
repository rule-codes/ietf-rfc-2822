import ASCII
import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Mailbox Tests` {
    typealias Mailbox = IETF.RFC.`2822`.Mailbox

    static let refused: [(String, Mailbox.Error)] = [
        ("", .empty),
        ("\u{E9}", .invalidFormat("\u{E9}")),
        ("a", .invalidAddrSpec(.missingAtSign("a"))),
        ("<a>", .invalidAddrSpec(.missingAtSign("a"))),
        ("<>", .invalidAddrSpec(.empty)),
        ("Jo> <a@b", .missingClosingAngleBracket("Jo> <a@b")),
        ("J\u{1}o <a@b>", .invalidDisplayName("J\u{1}o")),
    ]

    @Test(arguments: refused)
    func `text that is no mailbox is refused and named`(_ text: String, _ error: Mailbox.Error) {
        #expect(throws: error) { try Mailbox(ascii: [Byte](utf8: text)) }
        #expect(Mailbox(rawValue: text) == nil)
    }

    @Test(arguments: [
        ("a@b", nil, "a@b"),
        ("<a@b>", nil, "a@b"),
        (#""" <a@b>"#, nil, "a@b"),
        (" \tJo 2 Do\t <a@b>", "Jo 2 Do", "Jo 2 Do <a@b>"),
        (#""Do, Jo" <a@b>"#, "Do, Jo", #""Do, Jo" <a@b>"#),
        (#""Jo <a@b>"#, #""Jo"#, #""\"Jo" <a@b>"#),
        (#"Jo" <a@b>"#, #"Jo""#, #""Jo\"" <a@b>"#),
    ])
    func `a mailbox is written in one form, in octets and in codes`(_ text: String, _ name: String?, _ written: String) throws {
        let mailbox = try Mailbox(ascii: [Byte](utf8: text))
        #expect(mailbox.displayName == name)
        #expect(mailbox.description == written)
        #expect(String(mailbox) == written)
        var codes: [ASCII.Code] = []
        Mailbox.serialize(mailbox, into: &codes)
        #expect(String(ascii: codes) == written)
    }

    @Test
    func `a quotation mark and a backslash in a display name are escaped`() throws {
        let mailbox = try Mailbox(displayName: #"a"b\c"#, emailAddress: .init(localPart: "a", domain: .init("b")))
        let written = #""a\"b\\c" <a@b>"#
        #expect(mailbox.description == written)
        #expect(String(mailbox) == written)
        var codes: [ASCII.Code] = []
        Mailbox.serialize(mailbox, into: &codes)
        #expect(String(ascii: codes) == written)
    }

    @Test(arguments: [("\u{1F}", false), (" ", true), ("~", true), ("\u{7F}", false), ("\u{E9}", false)])
    func `a display name takes printable characters`(_ name: String, _ isTaken: Bool) throws {
        let address = try IETF.RFC.`2822`.AddrSpec(localPart: "a", domain: .init("b"))
        if isTaken {
            #expect(try Mailbox(displayName: name, emailAddress: address).displayName == name)
        } else {
            #expect(throws: Mailbox.Error.invalidDisplayName(name)) { try Mailbox(displayName: name, emailAddress: address) }
        }
    }
}
