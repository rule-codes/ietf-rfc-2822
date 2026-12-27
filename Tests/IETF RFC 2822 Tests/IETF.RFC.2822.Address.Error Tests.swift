import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Address.Error Tests` {
    @Test(arguments: [
        (IETF.RFC.`2822`.Address.Error.empty, "Address cannot be empty"),
        (.invalidMailbox(.empty), "Invalid mailbox: Mailbox cannot be empty"),
        (.invalidGroup("a"), "Invalid group format: 'a'"),
        (.missingGroupTerminator("a"), "Missing ';' terminator in group: 'a'"),
        (.invalidDisplayName("a"), "Invalid group display name (control byte or non-ASCII): 'a'"),
    ])
    func `an error says what is wrong`(_ error: IETF.RFC.`2822`.Address.Error, _ text: String) {
        #expect(error.description == text)
    }
}
