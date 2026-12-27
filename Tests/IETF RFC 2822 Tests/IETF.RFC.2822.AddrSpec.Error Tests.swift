import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.AddrSpec.Error Tests` {
    @Test(arguments: [
        (IETF.RFC.`2822`.AddrSpec.Error.empty, "Address specification cannot be empty"),
        (.missingAtSign("a"), "Missing '@' separator in 'a'"),
        (.invalidDomain("a"), "Invalid domain 'a': must be dot-atom or domain-literal per RFC 2822"),
    ])
    func `an error says what is wrong`(_ error: IETF.RFC.`2822`.AddrSpec.Error, _ text: String) {
        #expect(error.description == text)
    }
}
