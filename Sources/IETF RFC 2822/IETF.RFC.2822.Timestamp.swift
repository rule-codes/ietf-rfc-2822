public import ASCII
public import ASCII_Grammar
public import Binary
import INCITS_4

extension IETF.RFC.`2822` {

    @frozen public struct Timestamp {

        public let dayOfWeek: DayOfWeek?
        public let day: Int
        public let month: Month
        public let year: Int
        public let hour: Int
        public let minute: Int
        public let second: Int
        public let zone: Zone

        public init(
            dayOfWeek: DayOfWeek? = nil,
            day: some BinaryInteger,
            month: Month,
            year: some BinaryInteger,
            hour: some BinaryInteger,
            minute: some BinaryInteger,
            second: some BinaryInteger,
            zone: Zone = .offset(minutes: 0)
        ) throws(Error) {
            guard let year = Int(exactly: year) else { throw Error.invalidComponent("year", "\(year)") }
            guard let day = Int(exactly: day) else { throw Error.invalidComponent("day", "\(day)") }
            guard let hour = Int(exactly: hour) else { throw Error.invalidComponent("hour", "\(hour)") }
            guard let minute = Int(exactly: minute) else {
                throw Error.invalidComponent("minute", "\(minute)")
            }
            guard let second = Int(exactly: second) else {
                throw Error.invalidComponent("second", "\(second)")
            }
            try self.init(
                validating: dayOfWeek,
                day: day,
                month: month,
                year: year,
                hour: hour,
                minute: minute,
                second: second,
                zone: zone
            )
        }
    }
}

extension IETF.RFC.`2822`.Timestamp {

    init(
        validating dayOfWeek: DayOfWeek?,
        day: Int,
        month: Month,
        year: Int,
        hour: Int,
        minute: Int,
        second: Int,
        zone: Zone
    ) throws(Error) {
        guard year >= 0 && year <= 999_999_999 else { throw Error.invalidComponent("year", "\(year)") }
        guard day >= 1 && day <= Self.daysInMonth(month, year: year) else {
            throw Error.invalidComponent("day", "\(day)")
        }
        guard hour >= 0 && hour <= 23 else { throw Error.invalidComponent("hour", "\(hour)") }
        guard minute >= 0 && minute <= 59 else { throw Error.invalidComponent("minute", "\(minute)") }
        guard second >= 0 && second <= 60 else { throw Error.invalidComponent("second", "\(second)") }
        if case .offset(let minutes) = zone {
            guard minutes >= -5999 && minutes <= 5999 else {
                throw Error.invalidComponent("zone", "\(minutes)")
            }
        }

        self.dayOfWeek = dayOfWeek
        self.day = day
        self.month = month
        self.year = year
        self.hour = hour
        self.minute = minute
        self.second = second
        self.zone = zone
    }

    public init(
        dayOfWeek: DayOfWeek? = nil,
        day: some BinaryInteger,
        month: Month,
        year: some BinaryInteger,
        hour: some BinaryInteger,
        minute: some BinaryInteger,
        zone: Zone = .offset(minutes: 0)
    ) throws(Error) {
        try self.init(
            dayOfWeek: dayOfWeek,
            day: day,
            month: month,
            year: year,
            hour: hour,
            minute: minute,
            second: 0,
            zone: zone
        )
    }
}

extension IETF.RFC.`2822`.Timestamp {

    static func isLeapYear(_ year: Int) -> Bool {
        (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    }

    static func daysInMonth(_ month: Month, year: Int) -> Int {
        switch month {
        case .january, .march, .may, .july, .august, .october, .december: return 31
        case .april, .june, .september, .november: return 30
        case .february: return isLeapYear(year) ? 29 : 28
        }
    }

    static func daysBefore(_ month: Month) -> Int {
        switch month {
        case .january: return 0
        case .february: return 31
        case .march: return 59
        case .april: return 90
        case .may: return 120
        case .june: return 151
        case .july: return 181
        case .august: return 212
        case .september: return 243
        case .october: return 273
        case .november: return 304
        case .december: return 334
        }
    }
}

extension IETF.RFC.`2822`.Timestamp {

    private static func month(afterFebruary index: Int) -> Month {
        switch index {
        case 0: return .march
        case 1: return .april
        case 2: return .may
        case 3: return .june
        case 4: return .july
        case 5: return .august
        case 6: return .september
        case 7: return .october
        case 8: return .november
        case 9: return .december
        case 10: return .january
        default: return .february
        }
    }

    private static func dayOfWeek(afterMonday index: Int) -> DayOfWeek {
        switch index {
        case 0: return .monday
        case 1: return .tuesday
        case 2: return .wednesday
        case 3: return .thursday
        case 4: return .friday
        case 5: return .saturday
        default: return .sunday
        }
    }

    public init(secondsSinceEpoch: Double) throws(Error) {
        guard let sinceEpoch = Int64(exactly: secondsSinceEpoch.rounded(.down)),
            sinceEpoch >= -62_167_219_200 && sinceEpoch < 31_556_889_832_780_800
        else { throw Error.invalidComponent("secondsSinceEpoch", "\(secondsSinceEpoch)") }

        let seconds = sinceEpoch + 62_167_219_200
        let days = seconds / 86400
        let secondsOfDay = Int(seconds % 86400)

        let shifted = days + 146_037
        let dayOfEra = shifted % 146_097
        let yearOfEra = (dayOfEra - dayOfEra / 1460 + dayOfEra / 36524 - dayOfEra / 146_096) / 365
        let dayOfYear = dayOfEra - (365 * yearOfEra + yearOfEra / 4 - yearOfEra / 100)
        let month = Int((5 * dayOfYear + 2) / 153)

        try self.init(
            validating: Self.dayOfWeek(afterMonday: Int((days + 5) % 7)),
            day: Int(dayOfYear - (153 * Int64(month) + 2) / 5 + 1),
            month: Self.month(afterFebruary: month),
            year: Int(shifted / 146_097) * 400 + Int(yearOfEra) - (month < 10 ? 400 : 399),
            hour: secondsOfDay / 3600,
            minute: secondsOfDay % 3600 / 60,
            second: secondsOfDay % 60,
            zone: .offset(minutes: 0)
        )
    }

    public var secondsSinceEpoch: Double {
        let year = Int64(self.year)
        let leapDays = (year &+ 3) / 4 &- (year &+ 99) / 100 &+ (year &+ 399) / 400
        let leapDay = month.rawValue > 2 && Self.isLeapYear(self.year) ? 1 : 0
        let days = year &* 365 &+ leapDays &+ Int64(Self.daysBefore(month) &+ leapDay &+ day &- 1)
        let offset =
            switch zone {
            case .offset(let minutes): minutes
            case .unknown: 0
            }
        let secondsOfDay = Int64(hour &* 3600 &+ (minute &- offset) &* 60 &+ second)
        return Double(days &* 86400 &+ secondsOfDay &- 62_167_219_200)
    }
}

extension IETF.RFC.`2822`.Timestamp: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.secondsSinceEpoch == rhs.secondsSinceEpoch
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(secondsSinceEpoch)
    }
}

extension IETF.RFC.`2822`.Timestamp {

    static var textCapacity: Int { 31 }

    private static func text(for timestamp: Self) -> String {
        var out = ""
        out.reserveCapacity(textCapacity)
        timestamp.append(to: &out)
        return out
    }

    func append(to text: inout String) {
        Self.write(self) { text.unicodeScalars.append(Unicode.Scalar($0.underlying)) }
    }

    private static func write(_ timestamp: Self, _ emit: (ASCII.Code) -> Void) {
        func emitDigit(_ value: UInt) {
            emit(ASCII.Code(48 + UInt8(value % 10)))
        }
        func emitPair(_ value: UInt) {
            emitDigit(value / 10)
            emitDigit(value)
        }
        func emitYear(_ value: UInt) {
            if value >= 10000 {
                emitYear(value / 10)
            } else {
                emitPair(value / 100)
                emitDigit(value / 10)
            }
            emitDigit(value)
        }
        func emitText(_ text: String) {
            for code in IETF.RFC.`2822`.codes(text) { emit(code) }
        }

        if let dayOfWeek = timestamp.dayOfWeek {
            emitText(dayOfWeek.abbreviation)
            emit(ASCII.Code.comma)
            emit(ASCII.Code.space)
        }
        emitPair(timestamp.day.magnitude)
        emit(ASCII.Code.space)
        emitText(timestamp.month.abbreviation)
        emit(ASCII.Code.space)
        emitYear(timestamp.year.magnitude)
        emit(ASCII.Code.space)
        emitPair(timestamp.hour.magnitude)
        emit(ASCII.Code.colon)
        emitPair(timestamp.minute.magnitude)
        emit(ASCII.Code.colon)
        emitPair(timestamp.second.magnitude)
        emit(ASCII.Code.space)
        switch timestamp.zone {
        case .unknown:
            emitText("-0000")

        case .offset(let minutes):
            emit(minutes < 0 ? ASCII.Code.hyphen : ASCII.Code.plusSign)
            emitPair(minutes.magnitude / 60)
            emitPair(minutes.magnitude % 60)
        }
    }
}

extension IETF.RFC.`2822`.Timestamp: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ timestamp: IETF.RFC.`2822`.Timestamp,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        buffer.reserve(additional: textCapacity)
        write(timestamp) { buffer.append($0) }
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ timestamp: IETF.RFC.`2822`.Timestamp,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.reserve(additional: textCapacity)
        write(timestamp) { buffer.append($0.byte) }
    }
}

extension IETF.RFC.`2822`.Timestamp: ASCII.Parseable {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else { throw Error.empty }

        let codeArray: [ASCII.Code]
        do throws(ASCII.Code.Error) {
            codeArray = try bytes.map { byte throws(ASCII.Code.Error) in try ASCII.Code(byte) }
        } catch {
            throw Error.invalidFormat(String(decoding: bytes, as: UTF8.self))
        }

        var rest = IETF.RFC.`2822`.trimmed(codeArray[...])
        guard !rest.isEmpty else { throw Error.empty }

        let original = String(ascii: rest)

        func skipCFWS() {
            while let code = rest.first {
                if IETF.RFC.`2822`.isBlank(code) {
                    rest = rest.dropFirst()
                } else if code == ASCII.Code.leftParenthesis {
                    skipComment()
                } else {
                    break
                }
            }
        }

        func skipComment() {
            var depth = 0
            while let code = rest.popFirst() {
                if code == ASCII.Code.reverseSolidus {
                    rest = rest.dropFirst()
                } else if code == ASCII.Code.leftParenthesis {
                    depth &+= 1
                } else if code == ASCII.Code.rightParenthesis {
                    depth &-= 1
                    if depth == 0 { break }
                }
            }
        }

        func skip(_ separator: ASCII.Code) -> Bool {
            skipCFWS()
            guard rest.first == separator else { return false }
            rest = rest.dropFirst()
            return true
        }

        func letters() -> String {
            String(ascii: rest.prefix(3).prefix { $0.isLetter }).lowercased()
        }

        func parseDigits(in codes: ArraySlice<ASCII.Code>) -> (value: Int, count: Int)? {
            let digits = codes.prefix { $0.isDigit }
            guard let value = Int(String(ascii: digits)) else { return nil }
            rest = rest.dropFirst(digits.count)
            return (value, digits.count)
        }

        func parseZone() -> Zone? {
            if let sign = rest.first, sign == ASCII.Code.plusSign || sign == ASCII.Code.hyphen {
                rest = rest.dropFirst()
                guard let (value, count) = parseDigits(in: rest.prefix(4)), count == 4, value % 100 <= 59 else { return nil }
                let minutes = value / 100 * 60 + value % 100
                guard sign == ASCII.Code.hyphen else { return .offset(minutes: minutes) }
                return minutes == 0 ? .unknown : .offset(minutes: 0 - minutes)
            }

            let token = rest.prefix { $0.isLetter }
            guard !token.isEmpty else { return nil }
            rest = rest.dropFirst(token.count)
            switch String(ascii: token).uppercased() {
            case "UT", "GMT": return .offset(minutes: 0)
            case "EST": return .offset(minutes: -300)
            case "EDT": return .offset(minutes: -240)
            case "CST": return .offset(minutes: -360)
            case "CDT": return .offset(minutes: -300)
            case "MST": return .offset(minutes: -420)
            case "MDT": return .offset(minutes: -360)
            case "PST": return .offset(minutes: -480)
            case "PDT": return .offset(minutes: -420)
            default: return .unknown
            }
        }

        skipCFWS()
        var dayOfWeek: DayOfWeek?
        if let candidate = DayOfWeek(letters: letters()) {
            rest = rest.dropFirst(3)
            guard skip(ASCII.Code.comma) else { throw Error.invalidFormat(original) }
            dayOfWeek = candidate
        }

        skipCFWS()
        guard let (day, _) = parseDigits(in: rest.prefix(2)) else { throw Error.invalidFormat(original) }

        skipCFWS()
        guard let month = Month(letters: letters()) else { throw Error.invalidMonthName(String(ascii: rest)) }
        rest = rest.dropFirst(3)

        skipCFWS()
        guard let (yearValue, yearDigits) = parseDigits(in: rest.prefix(9)) else { throw Error.invalidFormat(original) }
        let century =
            switch yearDigits {
            case 2: yearValue < 50 ? 2000 : 1900
            case 3: 1900
            default: 0
            }

        skipCFWS()
        guard let (hour, _) = parseDigits(in: rest.prefix(2)), skip(ASCII.Code.colon) else {
            throw Error.invalidFormat(original)
        }

        skipCFWS()
        guard let (minute, _) = parseDigits(in: rest.prefix(2)) else { throw Error.invalidFormat(original) }

        var second = 0
        if skip(ASCII.Code.colon) {
            skipCFWS()
            guard let (value, _) = parseDigits(in: rest.prefix(2)) else { throw Error.invalidFormat(original) }
            second = value
        }

        skipCFWS()
        guard let zone = parseZone() else { throw Error.invalidZone(original) }

        skipCFWS()
        guard rest.isEmpty else { throw Error.invalidFormat(original) }

        try self.init(
            validating: dayOfWeek,
            day: day,
            month: month,
            year: yearValue &+ century,
            hour: hour,
            minute: minute,
            second: second,
            zone: zone
        )
    }
}

extension IETF.RFC.`2822`.Timestamp: Swift::RawRepresentable {

    public var rawValue: String { description }

    public init?(rawValue: String) {
        do throws(IETF.RFC.`2822`.Timestamp.Error) {
            try self.init(ascii: rawValue.utf8.lazy.map { Byte($0) })
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2822`.Timestamp: CustomStringConvertible {

    public var description: String {
        Self.text(for: self)
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.Timestamp: Codable {}
#endif
