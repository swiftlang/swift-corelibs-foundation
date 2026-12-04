// This source file is part of the Swift.org open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//

import CoreFoundation

class TestCFDate: XCTestCase {

    private func absoluteTime(_ year: Int32, _ month: Int8, _ day: Int8) -> CFAbsoluteTime {
        let gdate = CFGregorianDate(year: year, month: month, day: day, hour: 12, minute: 0, second: 0)
        return CFGregorianDateGetAbsoluteTime(gdate, nil)
    }

    func test_weekOfYear_earlyJanuary() {
        // Regression test: Jan 1-3 that fall in the previous year's last ISO week were
        // always reported as week 53, even when the previous year only has 52 weeks.
        let cases: [(year: Int32, month: Int8, day: Int8, week: Int32)] = [
            (2011, 1, 1, 52), // Saturday, 2010 has 52 weeks
            (2011, 1, 2, 52), // Sunday
            (2012, 1, 1, 52), // Sunday, 2011 has 52 weeks
            (2017, 1, 1, 52), // Sunday, 2016 has 52 weeks
            (2005, 1, 1, 53), // Saturday, 2004 is a leap year that began on a Thursday
            (2005, 1, 2, 53), // Sunday
            (2010, 1, 1, 53), // Friday, 2009 began on a Thursday
            (2010, 1, 3, 53), // Sunday
            (2010, 1, 4, 1),  // Monday, first ISO week of 2010
            (2014, 12, 29, 1), // Monday, first ISO week of 2015
        ]
        for c in cases {
            let week = CFAbsoluteTimeGetWeekOfYear(absoluteTime(c.year, c.month, c.day), nil)
            XCTAssertEqual(week, c.week, "\(c.year)-\(c.month)-\(c.day)")
        }
    }

    func test_weekOfYear_matchesISO8601Calendar() {
        var calendar = Calendar(identifier: .iso8601)
        calendar.timeZone = TimeZone(identifier: "GMT")!
        for year in Int32(1990)...Int32(2040) {
            let days: [(Int8, Int8)] = [(1, 1), (1, 2), (1, 3), (1, 4), (12, 28), (12, 29), (12, 30), (12, 31)]
            for (month, day) in days {
                let at = absoluteTime(year, month, day)
                let expected = calendar.component(.weekOfYear, from: Date(timeIntervalSinceReferenceDate: at))
                XCTAssertEqual(Int(CFAbsoluteTimeGetWeekOfYear(at, nil)), expected, "\(year)-\(month)-\(day)")
            }
        }
    }
}
