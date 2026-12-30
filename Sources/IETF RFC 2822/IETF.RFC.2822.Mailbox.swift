public import ASCII
public import ASCII_Grammar
public import Binary
import INCITS_4

extension IETF.RFC.`2822` {

    @frozen public struct Mailbox: Hashable {
        public let displayName: String?
        public let emailAddress: AddrSpec

        init(__unchecked: Void, displayName: String?, emailAddress: AddrSpec) {
            self.displayName = displayName
            self.emailAddress = emailAddress
        }

        public init(displayName: String? = nil, emailAddress: AddrSpec) throws(Error) {
            if let displayName { try Self.validateDisplayName(displayName) }
            self.init(__unchecked: (), displayName: displayName, emailAddress: emailAddress)
        }
    }
}

extension IETF.RFC.`2822`.Mailbox {

    static func validateDisplayName(_ displayName: String) throws(Error) {
        for byte in displayName.utf8 {
            guard byte < 0x80 else { throw Error.invalidDisplayName(displayName) }
            guard byte >= 0x20 && byte != 0x7F else {
                throw Error.invalidDisplayName(displayName)
            }
        }
    }

    fileprivate static func needsQuoting(_ displayName: String) -> Bool {
        IETF.RFC.`2822`.codes(displayName).contains { code in
            !code.isLetter && !code.isDigit && code != ASCII.Code.space
        }
    }

    static func list(_ codes: ArraySlice<ASCII.Code>) throws(Error) -> [Self] {
        var mailboxes: [Self] = []
        for piece in IETF.RFC.`2822`.split(codes, at: ASCII.Code.comma) {
            let trimmed = IETF.RFC.`2822`.trimmed(piece)
            if !trimmed.isEmpty { mailboxes.append(try Self(ascii: trimmed.lazy.map({ $0.byte }))) }
        }
        return mailboxes
    }
}

extension IETF.RFC.`2822`.Mailbox: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ mailbox: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        if let displayName = mailbox.displayName {
            if needsQuoting(displayName) {
                buffer.append(ASCII.Code.quotationMark)
                for code in IETF.RFC.`2822`.codes(displayName) {
                    if code == ASCII.Code.quotationMark || code == ASCII.Code.reverseSolidus {
                        buffer.append(ASCII.Code.reverseSolidus)
                    }
                    buffer.append(code)
                }
                buffer.append(ASCII.Code.quotationMark)
            } else {
                for code in IETF.RFC.`2822`.codes(displayName) { buffer.append(code) }
            }
            buffer.append(ASCII.Code.space)
            buffer.append(ASCII.Code.lessThanSign)
            IETF.RFC.`2822`.AddrSpec.serialize(mailbox.emailAddress, into: &buffer)
            buffer.append(ASCII.Code.greaterThanSign)
        } else {
            IETF.RFC.`2822`.AddrSpec.serialize(mailbox.emailAddress, into: &buffer)
        }
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ mailbox: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        if let displayName = mailbox.displayName {
            if needsQuoting(displayName) {
                buffer.append(ASCII.Code.quotationMark.byte)
                for code in IETF.RFC.`2822`.codes(displayName) {
                    if code == ASCII.Code.quotationMark || code == ASCII.Code.reverseSolidus {
                        buffer.append(ASCII.Code.reverseSolidus.byte)
                    }
                    buffer.append(code.byte)
                }
                buffer.append(ASCII.Code.quotationMark.byte)
            } else {
                for byte in displayName.utf8 { buffer.append(Byte(byte)) }
            }
            buffer.append(ASCII.Code.space.byte)
            buffer.append(ASCII.Code.lessThanSign.byte)
            IETF.RFC.`2822`.AddrSpec.serialize(mailbox.emailAddress, into: &buffer)
            buffer.append(ASCII.Code.greaterThanSign.byte)
        } else {
            IETF.RFC.`2822`.AddrSpec.serialize(mailbox.emailAddress, into: &buffer)
        }
    }
}

extension IETF.RFC.`2822`.Mailbox: ASCII.Parseable {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else { throw Error.empty }

        let codeArray: [ASCII.Code]
        do throws(ASCII.Code.Error) {
            codeArray = try bytes.map { byte throws(ASCII.Code.Error) in try ASCII.Code(byte) }
        } catch {
            throw Error.invalidFormat(String(decoding: bytes, as: UTF8.self))
        }

        if let openIndex = codeArray.lastIndex(of: ASCII.Code.lessThanSign) {

            let tail = codeArray[openIndex...].dropFirst()
            guard let closeIndex = tail.lastIndex(of: ASCII.Code.greaterThanSign) else {
                throw Error.missingClosingAngleBracket(String(decoding: bytes, as: UTF8.self))
            }

            var name = IETF.RFC.`2822`.trimmed(codeArray[..<openIndex])
            if name.first == ASCII.Code.quotationMark && name.last == ASCII.Code.quotationMark {
                name = name.dropFirst().dropLast()
            }
            let displayName = String(ascii: name)

            let emailAddress: IETF.RFC.`2822`.AddrSpec
            do throws(IETF.RFC.`2822`.AddrSpec.Error) {
                emailAddress = try IETF.RFC.`2822`.AddrSpec(ascii: tail[..<closeIndex].lazy.map { $0.byte })
            } catch {
                throw Error.invalidAddrSpec(error)
            }

            let validatedDisplayName = displayName.isEmpty ? nil : displayName
            if let validatedDisplayName {
                try Self.validateDisplayName(validatedDisplayName)
            }

            self.init(
                __unchecked: (),
                displayName: validatedDisplayName,
                emailAddress: emailAddress
            )
        } else {

            let emailAddress: IETF.RFC.`2822`.AddrSpec
            do throws(IETF.RFC.`2822`.AddrSpec.Error) {
                emailAddress = try IETF.RFC.`2822`.AddrSpec(ascii: bytes)
            } catch {
                throw Error.invalidAddrSpec(error)
            }

            self.init(__unchecked: (), displayName: nil, emailAddress: emailAddress)
        }
    }
}

extension IETF.RFC.`2822`.Mailbox: Swift::RawRepresentable {

    public var rawValue: String { description }

    public init?(rawValue: String) {
        do throws(IETF.RFC.`2822`.Mailbox.Error) {
            try self.init(ascii: rawValue.utf8.lazy.map { Byte($0) })
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2822`.Mailbox: CustomStringConvertible {

    public var description: String {
        guard let displayName else { return emailAddress.description }
        guard Self.needsQuoting(displayName) else { return "\(displayName) <\(emailAddress)>" }

        var escaped = ""
        escaped.reserveCapacity(displayName.count)
        for character in displayName {
            if character == "\"" || character == "\\" { escaped.append("\\") }
            escaped.append(character)
        }
        return "\"\(escaped)\" <\(emailAddress)>"
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.Mailbox: Codable {}
#endif
