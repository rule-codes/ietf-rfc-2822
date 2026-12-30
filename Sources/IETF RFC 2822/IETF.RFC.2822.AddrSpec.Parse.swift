public import Parser

extension IETF.RFC.`2822`.AddrSpec {

    @frozen public struct Parse<Input: Collection.Slice.`Protocol`>
    where Input: Sendable, Input.Element == UInt8 {
        @inlinable
        public init() {}
    }
}

extension IETF.RFC.`2822`.AddrSpec.Parse: Parsing {

    public typealias Failure = IETF.RFC.`2822`.AddrSpec.Parse<Input>.Error
    public typealias Body = Never

    @inlinable
    public func parse(_ input: inout Input) throws(Failure) -> Output {
        guard !input.isEmpty else { throw .empty }

        var rest = input
        var probe = input
        let localPart: Input
        if probe.removeFirst(ifEqual: 0x22) {
            var isEscaped = true
            var isClosed = false
            localPart = rest.removePrefix { octet in
                guard !isClosed else { return false }
                isClosed = octet == 0x22 && !isEscaped
                isEscaped = octet == 0x5C && !isEscaped
                return true
            }
        } else {
            localPart = rest.removePrefix { $0 != 0x40 }
        }

        guard !localPart.isEmpty else { throw .emptyLocalPart }
        guard rest.removeFirst(ifEqual: 0x40) else { throw .missingAtSign }

        let domain = rest.removePrefix { octet in
            octet != 0x20 && octet != 0x09 && octet != 0x2C
                && octet != 0x3E && octet != 0x0D && octet != 0x0A
        }
        guard !domain.isEmpty else { throw .emptyDomain }

        input = rest
        return Output(localPart: localPart, domain: domain)
    }
}

extension IETF.RFC.`2822`.AddrSpec.Parse: Swift.Equatable where Input: Swift.Equatable {}
extension IETF.RFC.`2822`.AddrSpec.Parse: Swift.Hashable where Input: Swift.Hashable {}
