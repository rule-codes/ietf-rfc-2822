import Foundation
import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Address.Kind Tests` {
    @Test
    func `an object with neither a mailbox nor a group is refused`() {
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(IETF.RFC.`2822`.Address.Kind.self, from: Data("{}".utf8))
        }
    }

    @Test
    func `a kind is encoded in the form it is decoded from`() throws {
        let mailbox = try #require(IETF.RFC.`2822`.Mailbox(rawValue: "a@b"))
        for kind in [IETF.RFC.`2822`.Address.Kind.mailbox(mailbox), .group("T", [mailbox, mailbox])] {
            let data = try JSONEncoder().encode(kind)
            #expect(try JSONDecoder().decode(IETF.RFC.`2822`.Address.Kind.self, from: data) == kind)
        }
    }
}
