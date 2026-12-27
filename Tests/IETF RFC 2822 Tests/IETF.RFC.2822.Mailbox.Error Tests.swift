import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Mailbox.Error Tests` {
    @Test(arguments: [
        (IETF.RFC.`2822`.Mailbox.Error.empty, "Mailbox cannot be empty"),
        (.invalidFormat("a"), "Invalid mailbox format 'a'"),
        (.missingClosingAngleBracket("a"), "Missing closing '>' in 'a'"),
        (.invalidAddrSpec(.empty), "Invalid address: Address specification cannot be empty"),
        (.invalidDisplayName("a"), "Invalid display name (control byte or non-ASCII): 'a'"),
    ])
    func `an error says what is wrong`(_ error: IETF.RFC.`2822`.Mailbox.Error, _ text: String) {
        #expect(error.description == text)
    }
}
