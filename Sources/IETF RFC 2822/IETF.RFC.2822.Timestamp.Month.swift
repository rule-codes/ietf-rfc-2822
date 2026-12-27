extension IETF.RFC.`2822`.Timestamp {

    @frozen public enum Month: Int, Hashable, CaseIterable {
        case january = 1
        case february
        case march
        case april
        case may
        case june
        case july
        case august
        case september
        case october
        case november
        case december
    }
}

extension IETF.RFC.`2822`.Timestamp.Month {

    public var abbreviation: String {
        switch self {
        case .january: return "Jan"
        case .february: return "Feb"
        case .march: return "Mar"
        case .april: return "Apr"
        case .may: return "May"
        case .june: return "Jun"
        case .july: return "Jul"
        case .august: return "Aug"
        case .september: return "Sep"
        case .october: return "Oct"
        case .november: return "Nov"
        case .december: return "Dec"
        }
    }
}

extension IETF.RFC.`2822`.Timestamp.Month {

    init?(letters: String) {
        switch letters {
        case "jan": self = .january
        case "feb": self = .february
        case "mar": self = .march
        case "apr": self = .april
        case "may": self = .may
        case "jun": self = .june
        case "jul": self = .july
        case "aug": self = .august
        case "sep": self = .september
        case "oct": self = .october
        case "nov": self = .november
        case "dec": self = .december
        default: return nil
        }
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.Timestamp.Month: Codable {}
#endif
