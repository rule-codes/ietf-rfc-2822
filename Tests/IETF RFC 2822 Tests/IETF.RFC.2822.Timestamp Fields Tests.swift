import Testing

@testable import IETF_RFC_2822

enum `IETF.RFC.2822.Timestamp Fields Tests` {}

extension `IETF.RFC.2822.Timestamp Fields Tests` {
    @Suite
    struct `Timestamp fields` {
        @Test
        func `fields of any integer type give the same timestamp`() throws {
            let fromInt = try IETF.RFC.`2822`.Timestamp(day: 13, month: .february, year: 2009, hour: 23, minute: 31, second: 30)
            let fromUInt8 = try IETF.RFC.`2822`.Timestamp(
                day: UInt8(13),
                month: .february,
                year: UInt16(2009),
                hour: UInt8(23),
                minute: UInt8(31),
                second: UInt8(30)
            )
            #expect(fromInt.day == fromUInt8.day)
            #expect(fromInt.year == fromUInt8.year)
            #expect(fromInt.hour == fromUInt8.hour)
            #expect(fromInt.minute == fromUInt8.minute)
            #expect(fromInt.second == fromUInt8.second)
        }

        @Test
        func `the second is zero when it is not given`() throws {
            let timestamp = try IETF.RFC.`2822`.Timestamp(day: 1, month: .january, year: 2000, hour: 0, minute: 0)
            #expect(timestamp.second == 0)
        }

        @Test
        func `a value that Int cannot hold is refused`() {
            #expect(throws: IETF.RFC.`2822`.Timestamp.Error.self) {
                try IETF.RFC.`2822`.Timestamp(day: 1, month: .january, year: UInt64.max, hour: 0, minute: 0)
            }
        }
    }
}
