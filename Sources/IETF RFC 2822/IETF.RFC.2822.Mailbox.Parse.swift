public import Parser

extension IETF.RFC.`2822`.Mailbox {

    @frozen public struct Parse<Input: Collection.Slice.`Protocol`>
    where Input: Sendable, Input.Element == UInt8 {
        @inlinable
        public init() {}
    }
}

extension IETF.RFC.`2822`.Mailbox.Parse: Parsing {

    public typealias Failure = IETF.RFC.`2822`.Mailbox.Parse<Input>.Error
    public typealias Body = Never

    @inlinable
    public func parse(_ input: inout Input) throws(Failure) -> Output {
        guard !input.isEmpty else { throw .empty }

        var rest = input
        let name = rest.removePrefix { $0 != 0x3C }
        let displayName: Input?
        var domain: Input

        if rest.removeFirst(ifEqual: 0x3C) {
            displayName = name.isEmpty ? nil : name
            domain = rest.removePrefix { $0 != 0x3E }
            guard rest.removeFirst(ifEqual: 0x3E) else { throw .unterminatedAngleBracket }
        } else {
            displayName = nil
            rest = input
            domain = rest.removePrefix { $0 != 0x2C && $0 != 0x0D && $0 != 0x0A }
        }

        guard let localPart = domain.removePrefix(beforeLast: 0x40) else { throw .missingAtSign }
        guard !localPart.isEmpty else { throw .emptyLocalPart }
        guard domain.removeFirst(ifEqual: 0x40), !domain.isEmpty else { throw .emptyDomain }

        input = rest
        return Output(displayName: displayName, localPart: localPart, domain: domain)
    }
}

extension IETF.RFC.`2822`.Mailbox.Parse: Swift.Equatable where Input: Swift.Equatable {}
extension IETF.RFC.`2822`.Mailbox.Parse: Swift.Hashable where Input: Swift.Hashable {}
