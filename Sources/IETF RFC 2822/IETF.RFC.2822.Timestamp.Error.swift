extension IETF.RFC.`2822`.Timestamp {

    @frozen public enum Error: Swift::Error, Equatable, CustomStringConvertible {
        case empty
        case invalidFormat(_ value: String)
        case invalidMonthName(_ value: String)
        case invalidZone(_ value: String)
        case invalidComponent(_ field: String, _ value: String)
    }
}

extension IETF.RFC.`2822`.Timestamp.Error {
    public var description: String {
        switch self {
        case .empty:
            return "Timestamp cannot be empty"

        case .invalidFormat(let value):
            return "Invalid RFC 2822 date-time format: '\(value)'"

        case .invalidMonthName(let value):
            return "Invalid RFC 2822 month name: '\(value)'"

        case .invalidZone(let value):
            return "Invalid RFC 2822 zone: '\(value)'"

        case .invalidComponent(let field, let value):
            return "Invalid \(field) value: '\(value)'"
        }
    }
}

extension IETF.RFC.`2822`.Timestamp.Error: Swift.Hashable {}
