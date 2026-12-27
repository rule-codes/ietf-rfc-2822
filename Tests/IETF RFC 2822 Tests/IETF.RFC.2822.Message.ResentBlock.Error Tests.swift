import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Message.ResentBlock.Error Tests` {
    @Test(arguments: [
        (IETF.RFC.`2822`.Message.ResentBlock.Error.empty, "Resent block cannot be empty"),
        (.missingResentDate("a"), "Resent block must contain Resent-Date: 'a'"),
        (.missingResentFrom("a"), "Resent block must contain Resent-From: 'a'"),
        (.invalidTimestamp(.empty), "Invalid timestamp in resent block: Timestamp cannot be empty"),
        (.invalidMailbox(.empty), "Invalid mailbox in resent block: Mailbox cannot be empty"),
        (.invalidAddress("Resent-To", value: "a"), "Invalid address in Resent-To: 'a'"),
        (.invalidMessageID(.empty), "Invalid message ID in resent block: Message ID cannot be empty"),
    ])
    func `an error says what is wrong`(_ error: IETF.RFC.`2822`.Message.ResentBlock.Error, _ text: String) {
        #expect(error.description == text)
    }
}
