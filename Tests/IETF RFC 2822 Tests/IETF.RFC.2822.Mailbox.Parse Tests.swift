import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Mailbox.Parse Tests` {
    @Test(arguments: [
        ("a@b@c.d, x", "", "a@b", "c.d", ", x"),
        ("a@b\rx", "", "a", "b", "\rx"),
        ("a@b\nx", "", "a", "b", "\nx"),
        ("Jo <a@b@c>>", "Jo ", "a@b", "c", ">"),
    ])
    func `the last at sign parts the address and the rest stays`(
        _ text: String,
        _ name: String,
        _ localPart: String,
        _ domain: String,
        _ rest: String
    ) throws {
        typealias Input = Collection.Slice.Bounded<UInt8>
        var input = Input(Array(text.utf8))
        let output = try IETF.RFC.`2822`.Mailbox.Parse<Input>().parse(&input)
        #expect(output.displayName == (name.isEmpty ? nil : Input(Array(name.utf8))))
        #expect(output.localPart == Input(Array(localPart.utf8)))
        #expect(output.domain == Input(Array(domain.utf8)))
        #expect(input == Input(Array(rest.utf8)))
    }
}
