import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Message.Received.NameValuePair.Error Tests` {
    @Test(arguments: [
        (IETF.RFC.`2822`.Message.Received.NameValuePair.Error.empty, "Name-value pair cannot be empty"),
        (.missingValue("a"), "Name-value pair missing value for name: 'a'"),
        (.invalidName("a"), "Invalid name in name-value pair: 'a'"),
        (.invalidValue("a"), "Invalid value in name-value pair: 'a'"),
    ])
    func `an error says what is wrong`(_ error: IETF.RFC.`2822`.Message.Received.NameValuePair.Error, _ text: String) {
        #expect(error.description == text)
    }
}
