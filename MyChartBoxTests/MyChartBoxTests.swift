// -----------------------------------------------------------------------------
// MyChartBoxTests.swift
// MyChartBox
//
// Copyright © 2026 Paul C. L. Willmott. All rights reserved.
//
// Permission is hereby granted, free of charge, to any person obtaining a copy 
// of this software and associated documentation files (the “Software”), to deal 
// in the Software without restriction, including without limitation the rights 
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell 
// copies of the Software, and to permit persons to whom the Software is 
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in 
// all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED “AS IS”, WITHOUT WARRANTY OF ANY KIND, EXPRESS OR 
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, 
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE 
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER 
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, 
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE 
// SOFTWARE.
// -----------------------------------------------------------------------------
//
// Revision History:
//
//     16/08/2026  Paul Willmott - MyChartBoxTests.swift created
// -----------------------------------------------------------------------------

import Testing
import Foundation
@testable import MyChartBox

struct MyChartBoxTests {

  // Swift Testing Documentation
  // https://developer.apple.com/documentation/testing

  @Test("chartNumber") func test_chartNumber() async throws {
    
    let ranges : [(start:String, chartNumber:Int)] = [
      ("1952-11-13T00:00:00Z", 0),
      ("1960-03-09T00:00:00Z", 382),
      ("1967-07-04T00:00:00Z", 764),
      ("1969-08-02T00:00:00Z", 873),
      ("2015-07-09T00:00:00Z", 3270),
    ]
    
    let dateFormatter = ISO8601DateFormatter()
    let utcTimeZone = TimeZone(identifier: "UTC")!
    dateFormatter.timeZone = utcTimeZone

    for range in ranges {
      let start =  dateFormatter.date(from:range.start)!
      #expect(chartNumber(date: start) == range.chartNumber)
      #expect(chartNumber2(chartType: .singles, date: start) == range.chartNumber)
    }
    
  }
  
  @Test("normalizeDate") func test_normalizeDate() async throws {
    
    let date = Date.now
    
    let formatter = DateFormatter()
    
    let components1 = formatter.calendar.dateComponents([.year, .month, .day], from: date)
    
    formatter.calendar.timeZone = TimeZone(identifier: "UTC")!

    let normalized = normalizeDate(localDate: date)
    
    let components2 = formatter.calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: normalized)

    #expect(components1.day == components2.day)
    #expect(components1.month == components2.month)
    #expect(components1.year == components2.year)
    #expect(components2.hour == 0)
    #expect(components2.minute == 0)
    #expect(components2.second == 0)

  }

  @Test("newChartDate") func test_NewChartDate() async throws {
   
    let dates : [(local:String, newYear:Int, newDate:String)] = [
      
      ("2000-02-29T00:00:00 -0400", 1999, "1999-02-28T00:00:00 +0000"),
      ("2000-02-29T00:00:00 -0400", 2024, "2024-02-29T00:00:00 +0000"),
      
      ("2000-02-28T00:00:00 -0400", 2024, "2024-02-28T00:00:00 +0000"),
      ("2000-02-28T00:00:00 -0400", 1999, "1999-02-28T00:00:00 +0000"),

      ("2001-02-28T00:00:00 -0400", 2024, "2024-02-28T00:00:00 +0000"),
      ("2001-02-28T00:00:00 -0400", 1999, "1999-02-28T00:00:00 +0000"),

      ("2000-03-01T00:00:00 -0400", 2024, "2024-03-01T00:00:00 +0000"),
      ("2000-03-01T00:00:00 -0400", 1999, "1999-03-01T00:00:00 +0000"),
      
      ("2001-03-01T00:00:00 -0400", 2024, "2024-03-01T00:00:00 +0000"),
      ("2001-03-01T00:00:00 -0400", 1999, "1999-03-01T00:00:00 +0000"),
      
      ("2001-12-31T00:00:00 -0400", 2020, "2020-12-31T00:00:00 +0000"),
      ("2001-12-31T00:00:00 -0400", 1999, "1999-12-31T00:00:00 +0000"),
      
      ("2000-12-31T00:00:00 -0400", 2024, "2024-12-31T00:00:00 +0000"),
      ("2000-12-31T00:00:00 -0400", 1999, "1999-12-31T00:00:00 +0000"),

      ("2001-01-01T00:00:00 -0400", 2000, "2000-01-01T00:00:00 +0000"),
      ("2001-01-01T00:00:00 -0400", 1999, "1999-01-01T00:00:00 +0000"),

      ("2000-01-01T00:00:00 -0400", 2024, "2024-01-01T00:00:00 +0000"),
      ("2000-01-01T00:00:00 -0400", 1999, "1999-01-01T00:00:00 +0000"),
      
    ]

    let localTimeZone = TimeZone(identifier: "Atlantic/Bermuda")!

    let localFormatter = ISO8601DateFormatter()
    localFormatter.timeZone = localTimeZone

    let utcFormatter = ISO8601DateFormatter()
    utcFormatter.timeZone = TimeZone(identifier: "UTC")

    for date in dates {
      
      let localDate = localFormatter.date(from: date.local)!

      let newDate = newChartDate(localDate: localDate, year: date.newYear)
 
      let testDate = utcFormatter.date(from: date.newDate)!
      
      #expect(newDate == testDate)
      
    }
    
  }
  
}
