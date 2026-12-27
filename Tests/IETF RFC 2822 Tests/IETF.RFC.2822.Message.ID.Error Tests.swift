import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Message.ID.Error Tests` {
    @Test(arguments: [
        (IETF.RFC.`2822`.Message.ID.Error.empty, "Message ID cannot be empty"),
        (.missingAngleBrackets("a"), "Message ID must be enclosed in angle brackets: 'a'"),
        (.missingAtSign("a"), "Message ID must contain '@': 'a'"),
        (.invalidIdLeft("a"), "Invalid id-left in message ID: 'a'"),
        (.invalidIdRight("a"), "Invalid id-right in message ID: 'a'"),
    ])
    func `an error says what is wrong`(_ error: IETF.RFC.`2822`.Message.ID.Error, _ text: String) {
        #expect(error.description == text)
    }
}
