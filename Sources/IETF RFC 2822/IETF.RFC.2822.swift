import ASCII
public import IETF_RFC
import INCITS_4

extension IETF.RFC {
    public enum `2822` {}
}

extension IETF.RFC.`2822` {

    public static let atextSymbols: Set<ASCII.Code> = [
        ASCII.Code.exclamationPoint,
        ASCII.Code.numberSign,
        ASCII.Code.dollarSign,
        ASCII.Code.percentSign,
        ASCII.Code.ampersand,
        ASCII.Code.apostrophe,
        ASCII.Code.asterisk,
        ASCII.Code.plusSign,
        ASCII.Code.hyphen,
        ASCII.Code.solidus,
        ASCII.Code.equalsSign,
        ASCII.Code.questionMark,
        ASCII.Code.circumflexAccent,
        ASCII.Code.underline,
        ASCII.Code.leftSingleQuotationMark,
        ASCII.Code.leftBrace,
        ASCII.Code.verticalLine,
        ASCII.Code.rightBrace,
        ASCII.Code.tilde,
    ]

    @inlinable
    public static func isAtext(_ code: ASCII.Code) -> Bool {
        code.isLetter || code.isDigit || atextSymbols.contains(code)
    }
}

extension IETF.RFC.`2822` {

    static func codes(_ text: String) -> LazyMapCollection<String.UTF8View, ASCII.Code> {
        text.utf8.lazy.map { ASCII.Code($0) }
    }

    static func isBlank(_ code: ASCII.Code) -> Bool {
        code == ASCII.Code.space || code == ASCII.Code.htab
    }

    static func isText(_ code: ASCII.Code) -> Bool {
        code != ASCII.Code.nul && code != ASCII.Code.lf && code != ASCII.Code.cr
    }

    static func trimmed(_ codes: ArraySlice<ASCII.Code>) -> ArraySlice<ASCII.Code> {
        var rest = codes.drop(while: isBlank)
        while let last = rest.last, isBlank(last) { rest = rest.dropLast() }
        return rest
    }

    static func split(_ codes: ArraySlice<ASCII.Code>, at separator: ASCII.Code) -> [ArraySlice<ASCII.Code>] {
        var pieces: [ArraySlice<ASCII.Code>] = []
        var piece = codes
        var rest = codes
        var inQuote = false
        var inBracket = false
        while let code = rest.popFirst() {
            if code == ASCII.Code.quotationMark && !inBracket {
                inQuote = !inQuote
            } else if code == ASCII.Code.lessThanSign && !inQuote {
                inBracket = true
            } else if code == ASCII.Code.greaterThanSign && !inQuote {
                inBracket = false
            } else if code == separator && !inQuote && !inBracket {
                pieces.append(piece.dropLast(rest.count).dropLast())
                piece = rest
            }
        }
        pieces.append(piece)
        return pieces
    }
}

extension RangeReplaceableCollection {

    mutating func reserve(additional: Int) {
        reserveCapacity(count &+ additional)
    }
}
