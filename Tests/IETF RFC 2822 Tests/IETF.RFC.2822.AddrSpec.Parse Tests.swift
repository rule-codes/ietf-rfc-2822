import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.AddrSpec.Parse Tests` {
    typealias Input = Collection.Slice.Bounded<UInt8>

    @Test(arguments: [" ", "\t", ",", ">", "\r", "\n"])
    func `a domain ends before a separator and the rest stays`(_ separator: String) throws {
        var input = Input(Array("a@b\(separator)x".utf8))
        let output = try IETF.RFC.`2822`.AddrSpec.Parse<Input>().parse(&input)
        #expect(output.localPart == Input(Array("a".utf8)))
        #expect(output.domain == Input(Array("b".utf8)))
        #expect(input == Input(Array("\(separator)x".utf8)))
    }

    @Test(arguments: [#""a"b@c"#, #""a@c"#, #""a\"@c"#])
    func `a quoted local part ends at its closing mark`(_ text: String) {
        var input = Input(Array(text.utf8))
        #expect(throws: IETF.RFC.`2822`.AddrSpec.Parse<Input>.Error.missingAtSign) {
            _ = try IETF.RFC.`2822`.AddrSpec.Parse<Input>().parse(&input)
        }
        #expect(input == Input(Array(text.utf8)))
    }

    @Test
    func `an escaped backslash does not escape the closing mark`() throws {
        var input = Input(Array(#""a\\"@c"#.utf8))
        let output = try IETF.RFC.`2822`.AddrSpec.Parse<Input>().parse(&input)
        #expect(output.localPart == Input(Array(#""a\\""#.utf8)))
    }
}
