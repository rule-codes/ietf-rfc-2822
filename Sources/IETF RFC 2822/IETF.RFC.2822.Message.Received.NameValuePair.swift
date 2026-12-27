public import ASCII
public import ASCII_Grammar
public import Binary
import INCITS_4

extension IETF.RFC.`2822`.Message.Received {

    @frozen public struct NameValuePair: Hashable {
        public let name: String
        public let value: String

        init(__unchecked: Void, name: String, value: String) {
            self.name = name
            self.value = value
        }

        public init(name: String, value: String) throws(Error) {
            guard
                !name.isEmpty,
                name.utf8.allSatisfy({ ASCII.Classification.isVisible($0) && $0 != ASCII.Code.semicolon.underlying })
            else { throw Error.invalidName(name) }
            guard value.utf8.allSatisfy({ ASCII.Classification.isPrintable($0) }) else {
                throw Error.invalidValue(value)
            }
            self.init(__unchecked: (), name: name, value: value)
        }
    }
}

extension IETF.RFC.`2822`.Message.Received.NameValuePair: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ pair: IETF.RFC.`2822`.Message.Received.NameValuePair,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        buffer.reserve(additional: pair.name.utf8.count + 1 + pair.value.utf8.count)
        for code in IETF.RFC.`2822`.codes(pair.name) { buffer.append(code) }
        if !pair.value.isEmpty {
            buffer.append(ASCII.Code.space)
            for code in IETF.RFC.`2822`.codes(pair.value) { buffer.append(code) }
        }
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ pair: IETF.RFC.`2822`.Message.Received.NameValuePair,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.reserve(additional: pair.name.utf8.count + 1 + pair.value.utf8.count)
        for byte in pair.name.utf8 { buffer.append(Byte(byte)) }
        if !pair.value.isEmpty {
            buffer.append(ASCII.Code.space.byte)
            for byte in pair.value.utf8 { buffer.append(Byte(byte)) }
        }
    }
}

extension IETF.RFC.`2822`.Message.Received.NameValuePair: ASCII.Parseable {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else { throw Error.empty }

        let codeArray: [ASCII.Code]
        do throws(ASCII.Code.Error) {
            codeArray = try bytes.map { byte throws(ASCII.Code.Error) in try ASCII.Code(byte) }
        } catch {
            throw Error.invalidName(String(decoding: bytes, as: UTF8.self))
        }

        let codes = IETF.RFC.`2822`.trimmed(codeArray[...])
        guard !codes.isEmpty else { throw Error.empty }

        let name = codes.prefix { !IETF.RFC.`2822`.isBlank($0) }
        let value = codes.dropFirst(name.count).drop(while: IETF.RFC.`2822`.isBlank)

        try self.init(name: String(ascii: name), value: String(ascii: value))
    }
}

extension IETF.RFC.`2822`.Message.Received.NameValuePair {

    static func list(_ codes: ArraySlice<ASCII.Code>) throws(Error) -> [Self] {
        var pairs: [Self] = []
        var name: String?
        for word in codes.split(whereSeparator: IETF.RFC.`2822`.isBlank) {
            let text = String(ascii: word)
            guard word.allSatisfy({ !$0.isControl }) else {
                throw name == nil ? Error.invalidName(text) : Error.invalidValue(text)
            }
            if let pending = name {
                pairs.append(Self(__unchecked: (), name: pending, value: text))
                name = nil
            } else {
                name = text
            }
        }
        if let name { pairs.append(Self(__unchecked: (), name: name, value: "")) }
        return pairs
    }
}

extension IETF.RFC.`2822`.Message.Received.NameValuePair: Swift::RawRepresentable {

    public var rawValue: String { description }

    public init?(rawValue: String) {
        do throws(IETF.RFC.`2822`.Message.Received.NameValuePair.Error) {
            try self.init(ascii: rawValue.utf8.lazy.map { Byte($0) })
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2822`.Message.Received.NameValuePair: CustomStringConvertible {

    public var description: String {
        value.isEmpty ? name : "\(name) \(value)"
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.Message.Received.NameValuePair: Codable {}
#endif
