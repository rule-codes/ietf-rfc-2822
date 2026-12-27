public import Binary
import INCITS_4

extension IETF.RFC.`2822` {

    @frozen public struct Message {
        public let fields: Fields
        public let body: Body?

        init(__unchecked: Void, fields: Fields, body: Body?) {
            self.fields = fields
            self.body = body
        }

        public init(fields: Fields, body: Body? = nil) {
            self.init(__unchecked: (), fields: fields, body: body)
        }
    }
}

extension IETF.RFC.`2822`.Message: Hashable {}

extension IETF.RFC.`2822`.Message {

    public init(
        fields: IETF.RFC.`2822`.Fields,
        body: String?
    ) {
        self.init(__unchecked: (), fields: fields, body: body.map { Body($0) })
    }
}

extension IETF.RFC.`2822`.Message: Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ message: IETF.RFC.`2822`.Message,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        IETF.RFC.`2822`.Fields.serialize(message.fields, into: &buffer)
        if let body = message.body {

            buffer.append(ASCII.Code.cr.byte)
            buffer.append(ASCII.Code.lf.byte)
            IETF.RFC.`2822`.Message.Body.serialize(body, into: &buffer)
        }
    }
}

extension IETF.RFC.`2822`.Message {

    private static func split(_ bytes: [Byte], at separator: [Byte]) -> (head: ArraySlice<Byte>, tail: ArraySlice<Byte>)? {
        var rest = bytes[...]
        while !rest.isEmpty {
            if rest.starts(with: separator) {
                return (bytes.dropLast(rest.count), rest.dropFirst(separator.count))
            }
            rest = rest.dropFirst()
        }
        return nil
    }

    public init<Bytes: Swift::Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else { throw Error.empty }

        let byteArray = [Byte](bytes)
        let (fieldsBytes, bodyBytes) =
            Self.split(byteArray, at: [ASCII.Code.cr.byte, ASCII.Code.lf.byte, ASCII.Code.cr.byte, ASCII.Code.lf.byte])
            ?? Self.split(byteArray, at: [ASCII.Code.lf.byte, ASCII.Code.lf.byte])
            ?? (byteArray[...], [])

        let fields: IETF.RFC.`2822`.Fields
        do throws(IETF.RFC.`2822`.Fields.Error) {
            fields = try IETF.RFC.`2822`.Fields(ascii: fieldsBytes)
        } catch {
            throw Error.invalidFields(error)
        }

        self.init(__unchecked: (), fields: fields, body: bodyBytes.isEmpty ? nil : Body(Array(bodyBytes)))
    }
}

extension IETF.RFC.`2822`.Message: Swift::RawRepresentable {

    public var rawValue: String { description }

    public init?(rawValue: String) {
        do throws(IETF.RFC.`2822`.Message.Error) {
            try self.init(binary: rawValue.utf8.lazy.map { Byte($0) })
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2822`.Message: CustomStringConvertible {

    public var description: String {
        var out: [Byte] = []
        IETF.RFC.`2822`.Message.serialize(self, into: &out)
        return String(decoding: out, as: UTF8.self)
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.Message: Codable {}
#endif
