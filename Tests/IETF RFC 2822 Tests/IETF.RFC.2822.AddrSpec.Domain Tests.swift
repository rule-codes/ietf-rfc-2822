import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.AddrSpec.Domain Tests` {
    typealias Domain = IETF.RFC.`2822`.AddrSpec.Domain

    @Test(arguments: ["", "\u{E9}", ".a", "a.", "a..b", "[a", "a]"])
    func `text that is no domain is refused and named`(_ text: String) {
        #expect(throws: IETF.RFC.`2822`.AddrSpec.Error.invalidDomain(text)) { try Domain(text) }
    }

    @Test(arguments: UInt8(0)...127)
    func `a domain literal takes each octet RFC 2822 names`(_ octet: UInt8) {
        let character = String(UnicodeScalar(octet))
        let isDText = ![0, 9, 10, 13, 32, 91, 92, 93, 127].contains(octet)
        #expect((Domain(rawValue: "[\(character)]") != nil) == isDText)
        #expect((Domain(rawValue: "[\\\(character)]") != nil) == [91, 92, 93].contains(octet))
    }
}
