import ASCII
import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Address Tests` {
    typealias Address = IETF.RFC.`2822`.Address

    static let refused: [(String, Address.Error)] = [
        ("", .empty),
        ("\u{E9}", .invalidGroup("\u{E9}")),
        ("a", .invalidMailbox(.invalidAddrSpec(.missingAtSign("a")))),
        ("T: a@b", .missingGroupTerminator("T: a@b")),
        ("T: a@b, c;", .invalidMailbox(.invalidAddrSpec(.missingAtSign("c")))),
        ("T\u{1}:;", .invalidDisplayName("T\u{1}")),
    ]

    @Test(arguments: refused)
    func `text that is no address is refused and named`(_ text: String, _ error: Address.Error) {
        #expect(throws: error) { try Address(ascii: [Byte](utf8: text)) }
        #expect(Address(rawValue: text) == nil)
    }

    @Test(arguments: [
        (" \tT\t : a@b\t,, Jo <c@d> ;", "T: a@b, Jo <c@d>;"),
        (#""T: U":a@b;"#, "T: U: a@b;"),
        (#""T:;"#, nil),
        (#"T: "a;b,c" <a@b>;"#, #"T: "a;b,c" <a@b>;"#),
        ("Jo <a@[x:y]>", "Jo <a@[x:y]>"),
        (#"T": a@b;"#, nil),
    ])
    func `an address is written in one form, in octets and in codes`(_ text: String, _ written: String?) throws {
        guard let address = Address(rawValue: text) else {
            #expect(written == nil)
            return
        }
        #expect(address.description == written)
        #expect(String(address) == written)
        var codes: [ASCII.Code] = []
        Address.serialize(address, into: &codes)
        #expect(String(ascii: codes) == written)
    }

    @Test
    func `a group without members has only its name and its marks`() throws {
        #expect(try Address(ascii: [Byte](utf8: "T:;")).description == "T:;")
    }
}
