import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Message.Received.Error Tests` {
    @Test(arguments: [
        (IETF.RFC.`2822`.Message.Received.Error.empty, "Received field cannot be empty"),
        (.missingSemicolon("a"), "Received field must contain semicolon before timestamp: 'a'"),
        (.missingTimestamp("a"), "Received field must contain timestamp after semicolon: 'a'"),
        (.invalidTimestamp(.empty), "Invalid timestamp in received field: Timestamp cannot be empty"),
        (.invalidNameValuePair(.empty), "Invalid name-value pair: Name-value pair cannot be empty"),
    ])
    func `an error says what is wrong`(_ error: IETF.RFC.`2822`.Message.Received.Error, _ text: String) {
        #expect(error.description == text)
    }
}
