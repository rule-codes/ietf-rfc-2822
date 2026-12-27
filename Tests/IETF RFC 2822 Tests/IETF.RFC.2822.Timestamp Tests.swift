import ASCII
import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Timestamp Tests` {
    typealias Timestamp = IETF.RFC.`2822`.Timestamp

    static let refused: [(String, Timestamp.Error)] = [
        ("", .empty),
        (" \t", .empty),
        ("\u{E9}", .invalidFormat("\u{E9}")),
        ("(", .invalidFormat("(")),
        ("Mon 1 Jan 2024 10:00 +0000", .invalidFormat("Mon 1 Jan 2024 10:00 +0000")),
        ("1 Foo 2024 10:00 +0000", .invalidMonthName("Foo 2024 10:00 +0000")),
        ("1 Ja", .invalidMonthName("Ja")),
        ("1 Jan", .invalidFormat("1 Jan")),
        ("1 Jan 2024", .invalidFormat("1 Jan 2024")),
        ("1 Jan 2024 10", .invalidFormat("1 Jan 2024 10")),
        ("1 Jan 2024 10:", .invalidFormat("1 Jan 2024 10:")),
        ("1 Jan 2024 10:00:", .invalidFormat("1 Jan 2024 10:00:")),
        ("1 Jan 2024 10:00", .invalidZone("1 Jan 2024 10:00")),
        ("1 Jan 2024 10:00 +000", .invalidZone("1 Jan 2024 10:00 +000")),
        ("1 Jan 2024 10:00 +0000 x", .invalidFormat("1 Jan 2024 10:00 +0000 x")),
        ("0 Jan 2024 10:00 +0000", .invalidComponent("day", "0")),
        ("30 Feb 2024 10:00 +0000", .invalidComponent("day", "30")),
        ("31 Apr 2024 10:00 +0000", .invalidComponent("day", "31")),
        ("1 Jan 2024 24:00 +0000", .invalidComponent("hour", "24")),
        ("1 Jan 2024 10:60 +0000", .invalidComponent("minute", "60")),
        ("1 Jan 2024 10:00:61 +0000", .invalidComponent("second", "61")),
    ]

    @Test(arguments: refused)
    func `text that is no timestamp is refused and named`(_ text: String, _ error: Timestamp.Error) {
        #expect(throws: error) { try Timestamp(ascii: [Byte](utf8: text)) }
        #expect(Timestamp(rawValue: text) == nil)
    }

    @Test(arguments: [
        ("(c)Mon(c),(c)1(c)Jan(c)2024(c)10(c):(c)00(c):(c)30(c)EST(c)", "Mon, 01 Jan 2024 10:00:30 -0500"),
        ("1 Jan 2024 10:00 +0000 (a (b) \\) \\( c)", "01 Jan 2024 10:00:00 +0000"),
        ("31 Dec 1998 23:59:60 +9959", "31 Dec 1998 23:59:60 +9959"),
        ("1 Jan 2024 10:00 -9959", "01 Jan 2024 10:00:00 -9959"),
        ("1 Jan 2024 10:00 -0000", "01 Jan 2024 10:00:00 -0000"),
        ("1 Jan 49 10:00 UT", "01 Jan 2049 10:00:00 +0000"),
        ("1 Jan 50 10:00 gmt", "01 Jan 1950 10:00:00 +0000"),
        ("1 Jan 103 10:00 EDT", "01 Jan 2003 10:00:00 -0400"),
        ("1 Jan 7 10:00 CST", "01 Jan 0007 10:00:00 -0600"),
        ("1 Jan 999999999 10:00 CDT", "01 Jan 999999999 10:00:00 -0500"),
        ("1 Jan 2024 10:00 MST", "01 Jan 2024 10:00:00 -0700"),
        ("1 Jan 2024 10:00 MDT", "01 Jan 2024 10:00:00 -0600"),
        ("1 Jan 2024 10:00 PST", "01 Jan 2024 10:00:00 -0800"),
        ("1 Jan 2024 10:00 PDT", "01 Jan 2024 10:00:00 -0700"),
    ])
    func `a timestamp is written in one form, in octets and in codes`(_ text: String, _ written: String) throws {
        let timestamp = try Timestamp(ascii: [Byte](utf8: text))
        #expect(timestamp.description == written)
        #expect(String(timestamp) == written)
        var codes: [ASCII.Code] = []
        Timestamp.serialize(timestamp, into: &codes)
        #expect(String(ascii: codes) == written)
    }

    @Test(arguments: [
        (0, "Mon, 01 Jan"), (31, "Thu, 01 Feb"), (60, "Fri, 01 Mar"), (91, "Mon, 01 Apr"),
        (121, "Wed, 01 May"), (152, "Sat, 01 Jun"), (182, "Mon, 01 Jul"), (213, "Thu, 01 Aug"),
        (244, "Sun, 01 Sep"), (274, "Tue, 01 Oct"), (305, "Fri, 01 Nov"), (335, "Sun, 01 Dec"),
    ])
    func `each month of a leap year begins on its day`(_ days: Int, _ written: String) throws {
        let seconds = Double(1_704_067_200 + days * 86400)
        let timestamp = try Timestamp(secondsSinceEpoch: seconds)
        #expect(timestamp.description == "\(written) 2024 00:00:00 +0000")
        #expect(timestamp.secondsSinceEpoch == seconds)
        #expect(try Timestamp(ascii: [Byte](utf8: timestamp.description)).description == timestamp.description)
    }

    private static func days(year: Int, month: Int, day: Int) -> Int {
        let y = month <= 2 ? year - 1 : year
        let era = (y >= 0 ? y : y - 399) / 400
        let yearOfEra = y - era * 400
        let dayOfYear = (153 * ((month + 9) % 12) + 2) / 5 + day - 1
        return era * 146_097 + yearOfEra * 365 + yearOfEra / 4 - yearOfEra / 100 + dayOfYear - 719_468
    }

    @Test(arguments: [0, 1, 3, 4, 99, 100, 101, 399, 400, 401, 1969, 1970, 2000, 2023, 123_456_789, 999_999_998, 999_999_999])
    func `the seconds since the epoch agree with checked arithmetic`(_ year: Int) throws {
        for month in Timestamp.Month.allCases {
            for day in [1, 17, 28] {
                let timestamp = try Timestamp(day: day, month: month, year: year, hour: 23, minute: 59, second: 60, zone: .offset(minutes: -5999))
                let seconds = Self.days(year: year, month: month.rawValue, day: day) * 86400 + 86400 + 5999 * 60
                #expect(timestamp.secondsSinceEpoch == Double(seconds))
            }
        }
    }

    @Test
    func `a moment and its date give each other across the whole range`() throws {
        var seconds = -62_167_219_200
        var step = 1
        while seconds < 9_000_000_000_000_000 {
            let timestamp = try Timestamp(secondsSinceEpoch: Double(seconds))
            #expect(timestamp.secondsSinceEpoch == Double(seconds))
            let days = Self.days(year: timestamp.year, month: timestamp.month.rawValue, day: timestamp.day)
            #expect(days * 86400 + timestamp.hour * 3600 + timestamp.minute * 60 + timestamp.second == seconds)
            seconds += step
            step = step * 21 / 20 + 86_399
        }
    }

    @Test
    func `the first and the last moment a timestamp can state`() throws {
        #expect(try Timestamp(secondsSinceEpoch: -62_167_219_200).description == "Sat, 01 Jan 0000 00:00:00 +0000")
        let last = try Timestamp(secondsSinceEpoch: 31_556_889_832_780_800.0.nextDown)
        #expect(last.description == "Fri, 31 Dec 999999999 23:59:56 +0000")
    }

    @Test(arguments: [Double.nan, .infinity, -.infinity, .greatestFiniteMagnitude, 31_556_889_832_780_800, -62_167_219_201, -62_167_219_200.5])
    func `a number of seconds outside every year is refused`(_ seconds: Double) {
        #expect(throws: Timestamp.Error.invalidComponent("secondsSinceEpoch", "\(seconds)")) {
            try Timestamp(secondsSinceEpoch: seconds)
        }
    }

    private static func make(
        day: Int128 = 1,
        year: Int128 = 2024,
        hour: Int128 = 0,
        minute: Int128 = 0,
        second: Int128 = 0,
        zone: Int = 0
    ) throws(Timestamp.Error) -> Timestamp {
        try Timestamp(day: day, month: .january, year: year, hour: hour, minute: minute, second: second, zone: .offset(minutes: zone))
    }

    @Test
    func `each part of a constructed timestamp is taken up to its limit`() throws {
        _ = try (Self.make(year: 0), Self.make(year: 999_999_999), Self.make(day: 31))
        _ = try (Self.make(hour: 23), Self.make(minute: 59), Self.make(second: 60))
        _ = try (Self.make(zone: -5999), Self.make(zone: 5999))
        for year in [-1, 1_000_000_000, Int128(Int.min), Int128(Int.max)] {
            #expect(throws: Timestamp.Error.invalidComponent("year", "\(year)")) { try Self.make(year: year) }
        }
        for day in [Int128]([0, 32]) {
            #expect(throws: Timestamp.Error.invalidComponent("day", "\(day)")) { try Self.make(day: day) }
        }
        for hour in [Int128]([-1, 24]) {
            #expect(throws: Timestamp.Error.invalidComponent("hour", "\(hour)")) { try Self.make(hour: hour) }
        }
        for minute in [Int128]([-1, 60]) {
            #expect(throws: Timestamp.Error.invalidComponent("minute", "\(minute)")) { try Self.make(minute: minute) }
        }
        for second in [Int128]([-1, 61]) {
            #expect(throws: Timestamp.Error.invalidComponent("second", "\(second)")) { try Self.make(second: second) }
        }
        for zone in [-6000, 6000, .min] {
            #expect(throws: Timestamp.Error.invalidComponent("zone", "\(zone)")) { try Self.make(zone: zone) }
        }
    }

    @Test
    func `a part that no Int holds is refused by its name`() {
        let large = Int128.max
        #expect(throws: Timestamp.Error.invalidComponent("year", "\(large)")) { try Self.make(year: large) }
        #expect(throws: Timestamp.Error.invalidComponent("day", "\(large)")) { try Self.make(day: large) }
        #expect(throws: Timestamp.Error.invalidComponent("hour", "\(large)")) { try Self.make(hour: large) }
        #expect(throws: Timestamp.Error.invalidComponent("minute", "\(large)")) { try Self.make(minute: large) }
        #expect(throws: Timestamp.Error.invalidComponent("second", "\(large)")) { try Self.make(second: large) }
    }
}
