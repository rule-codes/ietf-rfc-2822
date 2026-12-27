import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Fields.Error Tests` {
    @Test(arguments: [
        (IETF.RFC.`2822`.Fields.Error.empty, "Fields cannot be empty"),
        (.missingRequiredField("a"), "Missing required field: a"),
        (.invalidFieldFormat("a", "b"), "Invalid format for field 'a': 'b'"),
        (.invalidMailbox(.empty), "Invalid mailbox: Mailbox cannot be empty"),
        (.invalidAddress(.empty), "Invalid address: Address cannot be empty"),
        (.invalidMessageID(.empty), "Invalid message ID: Message ID cannot be empty"),
        (.invalidReturnPath(.empty), "Invalid Return-Path: Path cannot be empty"),
        (.invalidReceived(.empty), "Invalid Received: Received field cannot be empty"),
        (.invalidResentBlock(.empty), "Invalid resent block: Resent block cannot be empty"),
        (.misplacedField("a"), "Field out of trace, resent or origination order: a"),
    ])
    func `an error says what is wrong`(_ error: IETF.RFC.`2822`.Fields.Error, _ text: String) {
        #expect(error.description == text)
    }
}
