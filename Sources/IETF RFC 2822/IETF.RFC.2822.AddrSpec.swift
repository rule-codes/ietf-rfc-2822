public import ASCII
public import ASCII_Grammar
public import Binary
import INCITS_4

extension IETF.RFC.`2822` {

    @frozen public struct AddrSpec {
        public let localPart: String
        public let domain: Domain

        private init(
            __unchecked: Void,
            localPart: String,
            domain: Domain
        ) {
            self.localPart = localPart
            self.domain = domain
        }

        public init(
            localPart: String,
            domain: Domain
        ) throws(Error) {
            try Self.validate(localPart: localPart)
            self.init(__unchecked: (), localPart: localPart, domain: domain)
        }
    }
}

extension IETF.RFC.`2822`.AddrSpec: Hashable {
    public func hash(into hasher: inout Hasher) {

        hasher.combine(localPart)
        hasher.combine(domain)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.localPart == rhs.localPart && lhs.domain == rhs.domain
    }
}

extension IETF.RFC.`2822`.AddrSpec: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ addrSpec: IETF.RFC.`2822`.AddrSpec,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        buffer.reserve(additional: addrSpec.localPart.utf8.count + 1 + addrSpec.domain.value.utf8.count)
        for code in IETF.RFC.`2822`.codes(addrSpec.localPart) { buffer.append(code) }
        buffer.append(ASCII.Code.commercialAt)
        for code in IETF.RFC.`2822`.codes(addrSpec.domain.value) { buffer.append(code) }
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ addrSpec: IETF.RFC.`2822`.AddrSpec,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.reserve(additional: addrSpec.localPart.utf8.count + 1 + addrSpec.domain.value.utf8.count)
        for byte in addrSpec.localPart.utf8 { buffer.append(Byte(byte)) }
        buffer.append(ASCII.Code.commercialAt.byte)
        for byte in addrSpec.domain.value.utf8 { buffer.append(Byte(byte)) }
    }
}

extension IETF.RFC.`2822`.AddrSpec: ASCII.Parseable {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else { throw Error.empty }

        let text = String(decoding: bytes, as: UTF8.self)
        guard let at = text.utf8.lastIndex(of: ASCII.Code.commercialAt.underlying) else {
            throw Error.missingAtSign(text)
        }

        let localPart = String(Substring(text.utf8[..<at]))
        try Self.validate(localPart: localPart)
        let domain = try Domain(String(Substring(text.utf8[at...].dropFirst())))
        self.init(__unchecked: (), localPart: localPart, domain: domain)
    }
}

extension IETF.RFC.`2822`.AddrSpec {

    private static func validate(localPart: String) throws(Error) {
        guard localPart.utf8.allSatisfy({ $0 < 0x80 }) else { throw Error.invalidLocalPart(localPart) }
        let codes = IETF.RFC.`2822`.codes(localPart)
        guard isQuotedString(codes) || isDotAtom(codes) else { throw Error.invalidLocalPart(localPart) }
    }

    static func isDotAtom<Codes: BidirectionalCollection<ASCII.Code>>(_ codes: Codes) -> Bool {
        var previous = ASCII.Code.period
        for code in codes {
            guard code == ASCII.Code.period ? previous != ASCII.Code.period : IETF.RFC.`2822`.isAtext(code) else {
                return false
            }
            previous = code
        }
        return previous != ASCII.Code.period
    }

    private static func isQuotedString<Codes: BidirectionalCollection<ASCII.Code>>(_ codes: Codes) -> Bool {
        guard codes.count >= 2, codes.first == ASCII.Code.quotationMark, codes.last == ASCII.Code.quotationMark else {
            return false
        }
        var isEscaped = false
        for code in codes.dropFirst().dropLast() {
            if isEscaped {
                guard IETF.RFC.`2822`.isText(code) else { return false }
                isEscaped = false
            } else if code == ASCII.Code.reverseSolidus {
                isEscaped = true
            } else {
                let isQText =
                    IETF.RFC.`2822`.isText(code) && !IETF.RFC.`2822`.isBlank(code)
                    && code != ASCII.Code.quotationMark && code != ASCII.Code.del
                guard isQText else { return false }
            }
        }
        return !isEscaped
    }
}

extension IETF.RFC.`2822`.AddrSpec: Swift::RawRepresentable {

    public var rawValue: String { description }

    public init?(rawValue: String) {
        do throws(IETF.RFC.`2822`.AddrSpec.Error) {
            try self.init(ascii: rawValue.utf8.lazy.map { Byte($0) })
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2822`.AddrSpec: CustomStringConvertible {

    public var description: String {
        "\(localPart)@\(domain.value)"
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.AddrSpec: Codable {}
#endif
