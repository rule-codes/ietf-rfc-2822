public import ASCII
public import ASCII_Grammar
public import Binary
import INCITS_4

extension IETF.RFC.`2822`.Message {

    @frozen public struct ID {
        public let idLeft: String
        public let idRight: String

        init(__unchecked: Void, idLeft: String, idRight: String) {
            self.idLeft = idLeft
            self.idRight = idRight
        }

        public init(idLeft: String, idRight: String) throws(Error) {
            try Self.validate(idLeft: Self.codes(idLeft) { .invalidIdLeft(idLeft) })
            try Self.validate(idRight: Self.codes(idRight) { .invalidIdRight(idRight) })
            self.init(__unchecked: (), idLeft: idLeft, idRight: idRight)
        }
    }
}

extension IETF.RFC.`2822`.Message.ID {

    private static func codes(
        _ string: String,
        orThrow failure: () -> IETF.RFC.`2822`.Message.ID.Error
    ) throws(Error) -> LazyMapCollection<String.UTF8View, ASCII.Code> {
        guard string.utf8.allSatisfy({ $0 < 0x80 }) else {
            throw failure()
        }
        return IETF.RFC.`2822`.codes(string)
    }

    static func validate<Codes: BidirectionalCollection<ASCII.Code>>(idLeft codes: Codes) throws(Error) {
        if codes.count >= 2 && codes.first == ASCII.Code.quotationMark && codes.last == ASCII.Code.quotationMark {
            var isEscaped = false
            for code in codes.dropFirst().dropLast() {
                if isEscaped {
                    guard IETF.RFC.`2822`.isText(code) else {
                        throw Error.invalidIdLeft(String(ascii: codes))
                    }
                    isEscaped = false
                } else if code == ASCII.Code.reverseSolidus {
                    isEscaped = true
                } else {
                    let isValidQText =
                        (code >= 32 && code <= 126) && code != ASCII.Code.quotationMark
                    guard isValidQText else {
                        throw Error.invalidIdLeft(String(ascii: codes))
                    }
                }
            }
            if isEscaped {
                throw Error.invalidIdLeft(String(ascii: codes))
            }
        } else {
            guard IETF.RFC.`2822`.AddrSpec.isDotAtom(codes) else {
                throw Error.invalidIdLeft(String(ascii: codes))
            }
        }
    }

    static func validate<Codes: BidirectionalCollection<ASCII.Code>>(idRight codes: Codes) throws(Error) {
        if codes.first == ASCII.Code.leftSquareBracket && codes.last == ASCII.Code.rightSquareBracket {
            for code in codes.dropFirst().dropLast() {
                let isValidDText = (code >= 33 && code <= 90) || (code >= 94 && code <= 126)
                guard isValidDText else {
                    throw Error.invalidIdRight(String(ascii: codes))
                }
            }
        } else {
            guard IETF.RFC.`2822`.AddrSpec.isDotAtom(codes) else {
                throw Error.invalidIdRight(String(ascii: codes))
            }
        }
    }
}

extension IETF.RFC.`2822`.Message.ID: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(idLeft)
        hasher.combine(idRight.lowercased())
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.idLeft == rhs.idLeft && lhs.idRight.lowercased() == rhs.idRight.lowercased()
    }
}

extension IETF.RFC.`2822`.Message.ID: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ id: IETF.RFC.`2822`.Message.ID,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        buffer.reserve(additional: id.idLeft.utf8.count + id.idRight.utf8.count + 3)
        buffer.append(ASCII.Code.lessThanSign)
        for code in IETF.RFC.`2822`.codes(id.idLeft) { buffer.append(code) }
        buffer.append(ASCII.Code.commercialAt)
        for code in IETF.RFC.`2822`.codes(id.idRight) { buffer.append(code) }
        buffer.append(ASCII.Code.greaterThanSign)
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ id: IETF.RFC.`2822`.Message.ID,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.reserve(additional: id.idLeft.utf8.count + id.idRight.utf8.count + 3)
        buffer.append(ASCII.Code.lessThanSign.byte)
        for byte in id.idLeft.utf8 { buffer.append(Byte(byte)) }
        buffer.append(ASCII.Code.commercialAt.byte)
        for byte in id.idRight.utf8 { buffer.append(Byte(byte)) }
        buffer.append(ASCII.Code.greaterThanSign.byte)
    }
}

extension IETF.RFC.`2822`.Message.ID: ASCII.Parseable {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else { throw Error.empty }

        let codeArray: [ASCII.Code]
        do throws(ASCII.Code.Error) {
            codeArray = try bytes.map { byte throws(ASCII.Code.Error) in try ASCII.Code(byte) }
        } catch {
            throw Error.missingAngleBrackets(String(decoding: bytes, as: UTF8.self))
        }

        let codes = IETF.RFC.`2822`.trimmed(codeArray[...])
        guard !codes.isEmpty else { throw Error.empty }

        guard
            codes.first == ASCII.Code.lessThanSign
                && codes.last == ASCII.Code.greaterThanSign
        else {
            throw Error.missingAngleBrackets(String(decoding: bytes, as: UTF8.self))
        }

        let content = codes.dropFirst().dropLast()

        let fromAtSign = Self.afterQuotedString(content).drop { $0 != ASCII.Code.commercialAt }
        guard !fromAtSign.isEmpty else {
            throw Error.missingAtSign(String(decoding: bytes, as: UTF8.self))
        }

        let idLeftCodes = content.dropLast(fromAtSign.count)
        let idRightCodes = fromAtSign.dropFirst()

        try Self.validate(idLeft: idLeftCodes)
        try Self.validate(idRight: idRightCodes)

        self.init(
            __unchecked: (),
            idLeft: String(ascii: idLeftCodes),
            idRight: String(ascii: idRightCodes)
        )
    }
}

extension IETF.RFC.`2822`.Message.ID {

    private static func afterQuotedString(_ codes: ArraySlice<ASCII.Code>) -> ArraySlice<ASCII.Code> {
        guard codes.first == ASCII.Code.quotationMark else { return codes }
        var rest = codes.dropFirst()
        while let code = rest.popFirst() {
            if code == ASCII.Code.quotationMark { return rest }
            if code == ASCII.Code.reverseSolidus { rest = rest.dropFirst() }
        }
        return codes
    }

    static func list(_ codes: ArraySlice<ASCII.Code>) throws(Error) -> [Self] {
        var ids: [Self] = []
        for piece in IETF.RFC.`2822`.split(codes, at: ASCII.Code.space) {
            let trimmed = IETF.RFC.`2822`.trimmed(piece)
            if trimmed.first == ASCII.Code.lessThanSign { ids.append(try Self(ascii: trimmed.lazy.map({ $0.byte }))) }
        }
        return ids
    }
}

extension IETF.RFC.`2822`.Message.ID: Swift::RawRepresentable {

    public var rawValue: String { description }

    public init?(rawValue: String) {
        do throws(IETF.RFC.`2822`.Message.ID.Error) {
            try self.init(ascii: rawValue.utf8.lazy.map { Byte($0) })
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2822`.Message.ID: CustomStringConvertible {

    public var description: String {
        "<\(idLeft)@\(idRight)>"
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.Message.ID: Codable {}
#endif
