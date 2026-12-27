import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Message.Error Tests` {
    @Test
    func `an error says what is wrong`() {
        #expect(IETF.RFC.`2822`.Message.Error.empty.description == "Message cannot be empty")
        #expect(IETF.RFC.`2822`.Message.Error.invalidFields(.empty).description == "Invalid fields: Fields cannot be empty")
    }
}
