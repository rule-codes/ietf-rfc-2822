extension IETF.RFC.`2822`.Timestamp {

    @frozen public enum DayOfWeek: Int, Hashable, CaseIterable {
        case monday, tuesday, wednesday, thursday, friday, saturday, sunday
    }
}

extension IETF.RFC.`2822`.Timestamp.DayOfWeek {

    public var abbreviation: String {
        switch self {
        case .monday: return "Mon"
        case .tuesday: return "Tue"
        case .wednesday: return "Wed"
        case .thursday: return "Thu"
        case .friday: return "Fri"
        case .saturday: return "Sat"
        case .sunday: return "Sun"
        }
    }
}

extension IETF.RFC.`2822`.Timestamp.DayOfWeek {

    init?(letters: String) {
        switch letters {
        case "mon": self = .monday
        case "tue": self = .tuesday
        case "wed": self = .wednesday
        case "thu": self = .thursday
        case "fri": self = .friday
        case "sat": self = .saturday
        case "sun": self = .sunday
        default: return nil
        }
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.Timestamp.DayOfWeek: Codable {}
#endif
