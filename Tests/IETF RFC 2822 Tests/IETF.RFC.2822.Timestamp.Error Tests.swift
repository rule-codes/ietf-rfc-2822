import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Timestamp.Error Tests` {
    @Test(arguments: [
        (IETF.RFC.`2822`.Timestamp.Error.empty, "Timestamp cannot be empty"),
        (.invalidFormat("a"), "Invalid RFC 2822 date-time format: 'a'"),
        (.invalidMonthName("a"), "Invalid RFC 2822 month name: 'a'"),
        (.invalidZone("a"), "Invalid RFC 2822 zone: 'a'"),
        (.invalidComponent("a", "b"), "Invalid a value: 'b'"),
    ])
    func `an error says what is wrong`(_ error: IETF.RFC.`2822`.Timestamp.Error, _ text: String) {
        #expect(error.description == text)
    }
}
