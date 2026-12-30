public import ASCII
public import ASCII_Grammar
public import Binary
import INCITS_4

extension IETF.RFC.`2822`.Message {

    @frozen public struct Received: Hashable {
        public let tokens: [NameValuePair]
        public let timestamp: IETF.RFC.`2822`.Timestamp

        init(__unchecked: Void, tokens: [NameValuePair], timestamp: IETF.RFC.`2822`.Timestamp) {
            self.tokens = tokens
            self.timestamp = timestamp
        }

        public init(tokens: [NameValuePair], timestamp: IETF.RFC.`2822`.Timestamp) {
            self.init(__unchecked: (), tokens: tokens, timestamp: timestamp)
        }
    }
}

extension IETF.RFC.`2822`.Message.Received: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ received: IETF.RFC.`2822`.Message.Received,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        buffer.reserve(additional: 2 + IETF.RFC.`2822`.Timestamp.textCapacity)
        for (index, token) in received.tokens.enumerated() {
            if index > 0 { buffer.append(ASCII.Code.space) }
            NameValuePair.serialize(token, into: &buffer)
        }
        buffer.append(ASCII.Code.semicolon)
        buffer.append(ASCII.Code.space)
        IETF.RFC.`2822`.Timestamp.serialize(received.timestamp, into: &buffer)
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ received: IETF.RFC.`2822`.Message.Received,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.reserve(additional: 2 + IETF.RFC.`2822`.Timestamp.textCapacity)
        for (index, token) in received.tokens.enumerated() {
            if index > 0 { buffer.append(ASCII.Code.space.byte) }
            NameValuePair.serialize(token, into: &buffer)
        }
        buffer.append(ASCII.Code.semicolon.byte)
        buffer.append(ASCII.Code.space.byte)
        IETF.RFC.`2822`.Timestamp.serialize(received.timestamp, into: &buffer)
    }
}

extension IETF.RFC.`2822`.Message.Received: ASCII.Parseable {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else { throw Error.empty }

        let codeArray: [ASCII.Code]
        do throws(ASCII.Code.Error) {
            codeArray = try bytes.map { byte throws(ASCII.Code.Error) in try ASCII.Code(byte) }
        } catch {
            throw Error.missingSemicolon(String(decoding: bytes, as: UTF8.self))
        }

        guard let semicolonIndex = codeArray.lastIndex(of: ASCII.Code.semicolon) else {
            throw Error.missingSemicolon(String(decoding: bytes, as: UTF8.self))
        }

        let timestampCodes = IETF.RFC.`2822`.trimmed(codeArray[semicolonIndex...].dropFirst())
        guard !timestampCodes.isEmpty else {
            throw Error.missingTimestamp(String(decoding: bytes, as: UTF8.self))
        }

        let timestamp: IETF.RFC.`2822`.Timestamp
        do throws(IETF.RFC.`2822`.Timestamp.Error) {
            timestamp = try IETF.RFC.`2822`.Timestamp(ascii: timestampCodes.lazy.map { $0.byte })
        } catch {
            throw Error.invalidTimestamp(error)
        }

        let tokens: [NameValuePair]
        do throws(NameValuePair.Error) {
            tokens = try NameValuePair.list(codeArray[..<semicolonIndex])
        } catch {
            throw Error.invalidNameValuePair(error)
        }

        self.init(__unchecked: (), tokens: tokens, timestamp: timestamp)
    }
}

extension IETF.RFC.`2822`.Message.Received: Swift::RawRepresentable {

    public var rawValue: String { description }

    public init?(rawValue: String) {
        do throws(IETF.RFC.`2822`.Message.Received.Error) {
            try self.init(ascii: rawValue.utf8.lazy.map { Byte($0) })
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2822`.Message.Received: CustomStringConvertible {

    public var description: String {
        var result = ""
        result.reserveCapacity(2 + IETF.RFC.`2822`.Timestamp.textCapacity)
        for (index, token) in tokens.enumerated() {
            if index > 0 { result += " " }
            result += token.description
        }
        result += "; "
        timestamp.append(to: &result)
        return result
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.Message.Received: Codable {}
#endif
