import ASCII
import Binary
import INCITS_4

extension IETF.RFC.`2822`.AddrSpec {

    @frozen public struct Domain {

        public let value: String

        public init(_ value: String) throws(IETF.RFC.`2822`.AddrSpec.Error) {
            guard value.utf8.allSatisfy({ $0 < 0x80 }) else {
                throw IETF.RFC.`2822`.AddrSpec.Error.invalidDomain(value)
            }
            let codes = IETF.RFC.`2822`.codes(value)
            guard Self.isLiteral(codes) || IETF.RFC.`2822`.AddrSpec.isDotAtom(codes) else {
                throw IETF.RFC.`2822`.AddrSpec.Error.invalidDomain(value)
            }
            self.value = value
        }
    }
}

extension IETF.RFC.`2822`.AddrSpec.Domain: Hashable {

    public func hash(into hasher: inout Hasher) {
        hasher.combine(value.lowercased())
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.value.lowercased() == rhs.value.lowercased()
    }
}

extension IETF.RFC.`2822`.AddrSpec.Domain: Swift::RawRepresentable {

    public var rawValue: String { value }

    public init?(rawValue: String) {
        do throws(IETF.RFC.`2822`.AddrSpec.Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2822`.AddrSpec.Domain: CustomStringConvertible {

    public var description: String { value }
}

extension IETF.RFC.`2822`.AddrSpec.Domain {

    private static func isLiteral<Codes: BidirectionalCollection<ASCII.Code>>(_ codes: Codes) -> Bool {
        guard codes.first == ASCII.Code.leftSquareBracket, codes.last == ASCII.Code.rightSquareBracket else {
            return false
        }
        var isEscaped = false
        for code in codes.dropFirst().dropLast() {
            let isDelimiter =
                code == ASCII.Code.leftSquareBracket || code == ASCII.Code.rightSquareBracket
                || code == ASCII.Code.reverseSolidus
            if isEscaped {
                guard isDelimiter else { return false }
                isEscaped = false
            } else if code == ASCII.Code.reverseSolidus {
                isEscaped = true
            } else {
                let isDText =
                    IETF.RFC.`2822`.isText(code) && !IETF.RFC.`2822`.isBlank(code)
                    && !isDelimiter && code != ASCII.Code.del
                guard isDText else { return false }
            }
        }
        return !isEscaped
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.AddrSpec.Domain: Codable {}
#endif
