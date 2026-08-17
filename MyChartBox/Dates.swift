//
//  Dates.swift
//  MyChartBox
//
//  Created by Paul Willmott on 12/07/2020.
//  Copyright © 2020 Paul Willmott. All rights reserved.
//

import Foundation
/*
public func jdFromDate(date : Date) -> Double {
    let JD_JAN_1_1970_0000GMT = 2440587.5
    return JD_JAN_1_1970_0000GMT + date.timeIntervalSince1970 / 86400
}

public func dateFromJd(jd : Double) -> Date {
    let JD_JAN_1_1970_0000GMT = 2440587.5
    return  Date(timeIntervalSince1970: (jd - JD_JAN_1_1970_0000GMT) * 86400)
}

public func weekFromDate(chartId:Int, date: Date) -> Int {
  if chartId == 1 {
    let JD_NOV_18_1952 = 2434334.5
    return 1 + Int(jdFromDate(date: date) - JD_NOV_18_1952) / 7
  }
  let JD_JUL_24_1956 = 2435678.5
  return 1 + Int(jdFromDate(date: date) - JD_JUL_24_1956) / 7
}

public func dateFromWeek(chartId:Int, week: Int) -> Date {
  if chartId == 1 {
    let JD_NOV_18_1952 = 2434334.5
    let jd = Double((week - 1) * 7) + JD_NOV_18_1952
    return dateFromJd(jd: jd)
  }
  let JD_JUL_24_1956 = 2435678.5
  let jd = Double((week) * 7) + JD_JUL_24_1956
  return dateFromJd(jd: jd)
}

public enum DayOfWeek : Int {
  case Sunday = 1
  case Monday = 2
  case Tuesday = 3
  case Wednesday = 4
  case Thursday = 5
  case Friday = 6
  case Saturday = 7
}

public func chartDate(chartId:Int, week: Int) -> Date {

  if chartId == 1 {

    let node : [(String, DayOfWeek)] = [
      ("1952-11-14T00:00:00Z", DayOfWeek.Friday),
      ("1960-03-10T00:00:00Z", DayOfWeek.Thursday),
      ("1967-07-05T00:00:00Z", DayOfWeek.Wednesday),
      ("1969-08-03T00:00:00Z", DayOfWeek.Sunday),
      ("2015-07-10T00:00:00Z", DayOfWeek.Friday),
    ]
    
    let td = dateFromWeek(chartId:chartId, week: week)
    
    let dateFormatter = ISO8601DateFormatter()
    var dayOfWeek : DayOfWeek = DayOfWeek.Friday
    for n in node {
      let nd = dateFormatter.date(from:n.0)!
      if (nd > td) {
        break
      }
      dayOfWeek = n.1
    }
    let jd = jdFromDate(date: td) - Double(7 + DayOfWeek.Tuesday.rawValue - dayOfWeek.rawValue)
    let eric = dateFromJd(jd: jd)
    
//    print("\(eric)")
    
    return eric

  }
  else {

    let node : [(String, DayOfWeek)] = [
      ("1956-07-22T00:00:00Z", DayOfWeek.Sunday),
      ("2015-07-10T00:00:00Z", DayOfWeek.Friday),
    ]
    
    let td = dateFromWeek(chartId:chartId, week: week)
    
    let dateFormatter = ISO8601DateFormatter()
    var dayOfWeek : DayOfWeek = DayOfWeek.Friday
    for n in node {
      let nd = dateFormatter.date(from:n.0)!
      if (nd > td) {
        break
      }
      dayOfWeek = n.1
    }
    let jd = jdFromDate(date: td) - Double(7 + DayOfWeek.Tuesday.rawValue - dayOfWeek.rawValue)
    return dateFromJd(jd: jd)

  }
}
*/
public struct MyChartEntry : Codable {
  let chartDate : String?
  let chartId : String?
  let position : String?
  let lastWeek : String?
  let Peak : String?
  let Weeks : String?
  let title : String?
  let label : String?
  let catNo : String?
  let productType : String?
  let artist : String?
  let artistMyName : String?
  let artistSortName : String?
}

public func latestDate(chartId:Int) -> [MyChartEntry] {
  
  let conn = Database.getConnection()

  let shouldClose = conn.state != .Open
  
  if shouldClose {
    if conn.open() != .Open {
      return []
    }
  }
  
  var result : [MyChartEntry] = []
  
  let cmd = conn.createCommand()
   
  cmd.commandText =
  
  "SELECT T1.[\(CHART_ENTRY.CHART_DATE)], T2.[\(CHART.UKCHART_ID)], T1.[\(CHART_ENTRY.POSITION)], T1.[\(CHART_ENTRY.LAST_POSITION)], T1.[\(CHART_ENTRY.HIGHEST_POSITION)], T1.[\(CHART_ENTRY.WEEKS_ON_CHART)], T3.[\(CHART_LISTING.UKCHART_TITLE)], T5.[\(LABEL.UKCHART_NAME)], T3.[\(CHART_LISTING.CATALOGUE_NUMBER)], T3.[\(CHART_LISTING.PRODUCT_TYPE)], T4.[\(ARTIST.UKCHART_NAME)], T4.[\(ARTIST.ARTIST_NAME)], T4.[\(ARTIST.SORT_NAME)] FROM [\(TABLE.CHART_ENTRY)] AS T1 INNER JOIN [\(TABLE.CHART)] AS T2 ON T1.[\(CHART_ENTRY.CHART_ID)] = T2.[\(CHART.CHART_ID)] INNER JOIN [\(TABLE.CHART_LISTING)] AS T3 ON T1.[\(CHART_ENTRY.CHART_LISTING_ID)] = T3.[\(CHART_LISTING.CHART_LISTING_ID)] INNER JOIN [\(TABLE.ARTIST)] AS T4 ON T4.[\(ARTIST.ARTIST_ID)] = T3.[\(CHART_LISTING.ARTIST_ID)] INNER JOIN [\(TABLE.LABEL)] AS T5 ON T3.[\(CHART_LISTING.LABEL_ID)] = T5.[\(LABEL.LABEL_ID)] WHERE T1.[\(CHART_ENTRY.CHART_ID)] = @\(CHART_ENTRY.CHART_ID) ORDER BY T1.[\(CHART_ENTRY.CHART_DATE)] "
  
  cmd.parameters.addWithValue(key: "@\(CHART_ENTRY.CHART_ID)", value: chartId)

  if let reader = cmd.executeReader() {

    while reader.read() {
      
      let item = MyChartEntry(
        chartDate: reader.getString(index: 0),
        chartId: reader.getString(index: 1),
        position: reader.getString(index: 2),
        lastWeek: reader.getString(index: 3),
        Peak: reader.getString(index: 4),
        Weeks: reader.getString(index: 5),
        title: reader.getString(index: 6),
        label: reader.getString(index: 7),
        catNo: reader.getString(index: 8),
        productType: reader.getString(index: 9),
        artist: reader.getString(index: 10),
        artistMyName: reader.getString(index: 11),
        artistSortName: reader.getString(index: 12))
      
      result.append(item)

    }
    
    reader.close()
    
  }
  
  if shouldClose {
    conn.close()
  }
  
  return result

}

public func entryCount(chartType:ChartType, date:Date) -> Int {
  
  let conn = Database.getConnection()

  let shouldClose = conn.state != .Open
  if shouldClose {
    if conn.open() != .Open {
      return 0
    }
  }
  
  var count : Int = 0
  
  let cmd = conn.createCommand()
    
  cmd.commandText = "SELECT COUNT([\(CHART_ENTRY.CHART_ENTRY_ID)]) AS NUM FROM [\(TABLE.CHART_ENTRY)] WHERE [\(CHART_ENTRY.CHART_DATE)] = @\(CHART_ENTRY.CHART_DATE)  AND [\(CHART_ENTRY.CHART_ID)] = @\(CHART_ENTRY.CHART_ID)"
  
  cmd.parameters.addWithValue(key: "@\(CHART_ENTRY.CHART_DATE)", value: date)
  cmd.parameters.addWithValue(key: "@\(CHART_ENTRY.CHART_ID)", value: chartType.rawValue)

  if let reader = cmd.executeReader() {
    
    if reader.read() {
      if let num = reader.getInt(index: 0) {
        count = num
      }
    }
    
    reader.close()
    
  }
  
  if shouldClose {
    conn.close()
  }
  
  return count

}

public func doneCount(chartId:Int) -> Int {
  
  let conn = Database.getConnection()

  let shouldClose = conn.state != .Open
  if shouldClose {
    if conn.open() != .Open {
      return 0
    }
  }
  
  var count : Int = 0
  
  let cmd = conn.createCommand()
    
  cmd.commandText = "SELECT COUNT([\(CHART_ENTRY.CHART_DATE)]) AS NUM FROM [\(TABLE.CHART_ENTRY)] WHERE [\(CHART_ENTRY.CHART_ID)] = @\(CHART_ENTRY.CHART_ID) GROUP BY [\(CHART_ENTRY.CHART_DATE)] ORDER BY [\(CHART_ENTRY.CHART_DATE)]"

  cmd.parameters.addWithValue(key: "@\(CHART_ENTRY.CHART_ID)", value: chartId)

  if let reader = cmd.executeReader() {
    
    while reader.read() {
      if reader.getInt(index: 0) != nil {
        count += 1
      }
    }
    
    reader.close()
    
  }
  
  if shouldClose {
    conn.close()
  }
  
  return count

}

public func timeString(milliseconds:Int) -> String {
  let rawHours = Double(milliseconds / 1000) / (60.0 * 60.0)
  let intHours = Int(rawHours)
  let rawMinutes = (rawHours - Double(intHours)) * 60.0
  let intMinutes = Int(rawMinutes)
  let rawSeconds = (rawMinutes - Double(intMinutes)) * 60.0
  let intSeconds = Int(rawSeconds)
  if intHours == 0 {
    return String(format: "%d:%02d", intMinutes, intSeconds)
  }
  return String(format: "%d:%02d:%02d", intHours, intMinutes, intSeconds)
}

// ****************** NEW STUFF ***********************

private var ranges : [(start:Date, end:Date?, numberOfWeeks:Int?)] = []

private let utcTimeZone = TimeZone(identifier: "UTC")!

public func isLeapYear(_ year: Int) -> Bool {
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)
}

public func setRanges() {

  guard ranges.isEmpty else {
    return
  }
  
  let dateFormatter = ISO8601DateFormatter()
  dateFormatter.timeZone = utcTimeZone
  
  let _ranges : [(start:String, end:String?, numberOfWeeks:Int?)] = [
    ("1952-11-13T00:00:00Z", "1960-03-08T00:00:00Z", 382),
    ("1960-03-09T00:00:00Z", "1967-07-03T00:00:00Z", 382),
    ("1967-07-04T00:00:00Z", "1969-08-01T00:00:00Z", 109),
    ("1969-08-02T00:00:00Z", "2015-07-08T00:00:00Z", 2397),
    ("2015-07-09T00:00:00Z", nil, nil),
    ]

  for range in _ranges {
    
    let start =  dateFormatter.date(from:range.start)!
    
    var end : Date?
    if let rangeEnd = range.end {
      end =  dateFormatter.date(from:rangeEnd)
    }
    
    ranges.append((start, end, range.numberOfWeeks))

  }
  
}

private var specialDates : [(start:Date, end:Date)] = []

public func setSpecialDates()
{
  guard specialDates.isEmpty else {
    return
  }
  
  let dateFormatter = ISO8601DateFormatter()
  dateFormatter.timeZone = utcTimeZone
  
  let _specialDates : [(start:String, end:String)] = [
    
    ("1960-03-03T00:00:00Z", "1960-03-08T00:00:00Z"),
    ("1967-06-28T00:00:00Z", "1967-07-03T00:00:00Z"),
    ("1969-07-29T00:00:00Z", "1969-08-01T00:00:00Z"),
    ("2015-07-04T00:00:00Z", "2015-07-08T00:00:00Z"),
  ]
  
  for specialDate in _specialDates {
    let start =  dateFormatter.date(from:specialDate.start)!
    let end =  dateFormatter.date(from:specialDate.end)!
    specialDates.append((start, end))
  }

}

extension Calendar {
  
  func numberOfWeeksBetween(_ from: Date, and to: Date) -> Int {
    let fromDate = startOfDay(for: from)
    let toDate = startOfDay(for: to)
    let numberOfDays = dateComponents([.day], from: fromDate, to: toDate)
    return Int(Double(numberOfDays.day!) / 7.0)
  }
  
}

public func chartNumber(date:Date) -> Int? {
  
  setRanges()
  
  guard date >= ranges[0].start else {
    return nil
  }
  
  var result = 0
  var index = 0
  
  while index < ranges.count, let end = ranges[index].end, end < date, let numberOfWeeks = ranges[index].numberOfWeeks {
    result += numberOfWeeks
    index += 1
  }

  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = utcTimeZone

  result += calendar.numberOfWeeksBetween(ranges[index].start, and: date)
  
  return result
  
}

public func albumChartNumber(date:Date) -> Int? {
  
  var ranges : [(start:Date, end:Date?, numberOfWeeks:Int?)] = []

  let dateFormatter = ISO8601DateFormatter()
  dateFormatter.timeZone = utcTimeZone
  
  let _ranges : [(start:String, end:String?, numberOfWeeks:Int?)] = [
    ("1956-07-21T00:00:00Z", "2015-07-08T00:00:00Z", 3077),
    ("2015-07-09T00:00:00Z", nil, nil),
    ]

  for range in _ranges {
    
    let start =  dateFormatter.date(from:range.start)!
    
    var end : Date?
    if let rangeEnd = range.end {
      end =  dateFormatter.date(from:rangeEnd)
    }
    
    ranges.append((start, end, range.numberOfWeeks))

  }

  guard date >= ranges[0].start else {
    return nil
  }
  
  var result = 0
  var index = 0
  
  while index < ranges.count, let end = ranges[index].end, end < date, let numberOfWeeks = ranges[index].numberOfWeeks {
    result += numberOfWeeks
    index += 1
  }

  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = utcTimeZone

  result += calendar.numberOfWeeksBetween(ranges[index].start, and: date)
  
  return result
  
}

public func chartPublishDate(chartNumber:Int) -> Date? {
 
  setRanges()
  
  guard chartNumber >= 0 else {
    return nil
  }
  
  var temp = chartNumber
  var index = 0
  
  while index < ranges.count, let numberOfWeeks = ranges[index].numberOfWeeks, temp >= numberOfWeeks {
    temp -= numberOfWeeks
    index += 1
  }
  
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = utcTimeZone

  return calendar.date(byAdding: .day, value: temp * 7 + 1, to: calendar.startOfDay(for:  ranges[index].start))
  
}

public func albumChartPublishDate(chartNumber:Int) -> Date? {
 
  var ranges : [(start:Date, end:Date?, numberOfWeeks:Int?)] = []

  let dateFormatter = ISO8601DateFormatter()
  dateFormatter.timeZone = utcTimeZone
  
  let _ranges : [(start:String, end:String?, numberOfWeeks:Int?)] = [
    ("1956-07-21T00:00:00Z", "2015-07-08T00:00:00Z", 3077),
    ("2015-07-09T00:00:00Z", nil, nil),
    ]

  for range in _ranges {
    
    let start =  dateFormatter.date(from:range.start)!
    
    var end : Date?
    if let rangeEnd = range.end {
      end =  dateFormatter.date(from:rangeEnd)
    }
    
    ranges.append((start, end, range.numberOfWeeks))

  }

  guard chartNumber >= 0 else {
    return nil
  }
  
  var temp = chartNumber
  var index = 0
  
  while index < ranges.count, let numberOfWeeks = ranges[index].numberOfWeeks, temp >= numberOfWeeks {
    temp -= numberOfWeeks
    index += 1
  }
  
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = utcTimeZone

  return calendar.date(byAdding: .day, value: temp * 7 + 1, to: calendar.startOfDay(for:  ranges[index].start))
  
}

public func chartStartDate(chartNumber:Int) -> Date? {
  
  setRanges()
  
  guard chartNumber >= 0 else {
    return nil
  }
  
  var temp = chartNumber
  var index = 0
  
  while index < ranges.count, let numberOfWeeks = ranges[index].numberOfWeeks, temp >= numberOfWeeks {
    temp -= numberOfWeeks
    index += 1
  }
  
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = utcTimeZone

  return calendar.date(byAdding: .day, value: temp * 7, to: calendar.startOfDay(for:  ranges[index].start))

}

public func albumChartStartDate(chartNumber:Int) -> Date? {
  
  var ranges : [(start:Date, end:Date?, numberOfWeeks:Int?)] = []

  let dateFormatter = ISO8601DateFormatter()
  dateFormatter.timeZone = utcTimeZone
  
  let _ranges : [(start:String, end:String?, numberOfWeeks:Int?)] = [
    ("1956-07-21T00:00:00Z", "2015-07-08T00:00:00Z", 3077),
    ("2015-07-09T00:00:00Z", nil, nil),
    ]

  for range in _ranges {
    
    let start =  dateFormatter.date(from:range.start)!
    
    var end : Date?
    if let rangeEnd = range.end {
      end =  dateFormatter.date(from:rangeEnd)
    }
    
    ranges.append((start, end, range.numberOfWeeks))

  }

  guard chartNumber >= 0 else {
    return nil
  }
  
  var temp = chartNumber
  var index = 0
  
  while index < ranges.count, let numberOfWeeks = ranges[index].numberOfWeeks, temp >= numberOfWeeks {
    temp -= numberOfWeeks
    index += 1
  }
  
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = utcTimeZone

  return calendar.date(byAdding: .day, value: temp * 7, to: calendar.startOfDay(for:  ranges[index].start))

}

public func chartEndDate(chartNumber:Int) -> Date? {
  
  setRanges()
  
  guard chartNumber >= 0 else {
    return nil
  }
  
  var specialDates : [(start:Date, end:Date)] = []

  let dateFormatter = ISO8601DateFormatter()
  dateFormatter.timeZone = TimeZone(identifier: "UTC")
  
  let _specialDates : [(start:String, end:String)] = [
    ("1960-03-03T00:00:00Z", "1960-03-08T00:00:00Z"),
    ("1967-06-28T00:00:00Z", "1967-07-03T00:00:00Z"),
    ("1969-07-29T00:00:00Z", "1969-08-01T00:00:00Z"),
    ("2015-07-04T00:00:00Z", "2015-07-08T00:00:00Z"),
  ]
  
  for specialDate in _specialDates {
    let start =  dateFormatter.date(from:specialDate.start)!
    let end =  dateFormatter.date(from:specialDate.end)!
    specialDates.append((start, end))
  }

  var temp = chartNumber
  var index = 0
  
  while index < ranges.count, let numberOfWeeks = ranges[index].numberOfWeeks, temp >= numberOfWeeks {
    temp -= numberOfWeeks
    index += 1
  }
  
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = utcTimeZone

  let result = calendar.date(byAdding: .day, value: temp * 7, to: calendar.startOfDay(for:  ranges[index].start))!
  
  for specialDate in specialDates {
    if specialDate.start == result {
      return specialDate.end
    }
  }
  
  return calendar.date(byAdding: .day, value: 6, to: result)!
  
}

public func albumChartEndDate(chartNumber:Int) -> Date? {
  
  var ranges : [(start:Date, end:Date?, numberOfWeeks:Int?)] = []

  let dateFormatter = ISO8601DateFormatter()
  dateFormatter.timeZone = utcTimeZone
  
  let _ranges : [(start:String, end:String?, numberOfWeeks:Int?)] = [
    ("1956-07-21T00:00:00Z", "2015-07-08T00:00:00Z", 3077),
    ("2015-07-09T00:00:00Z", nil, nil),
    ]

  for range in _ranges {
    
    let start =  dateFormatter.date(from:range.start)!
    
    var end : Date?
    if let rangeEnd = range.end {
      end =  dateFormatter.date(from:rangeEnd)
    }
    
    ranges.append((start, end, range.numberOfWeeks))

  }

  guard chartNumber >= 0 else {
    return nil
  }
  
  var specialDates : [(start:Date, end:Date)] = []

  let _specialDates : [(start:String, end:String)] = [
    ("2015-07-04T00:00:00Z", "2015-07-08T00:00:00Z"),
  ]
  
  for specialDate in _specialDates {
    let start =  dateFormatter.date(from:specialDate.start)!
    let end =  dateFormatter.date(from:specialDate.end)!
    specialDates.append((start, end))
  }

  var temp = chartNumber
  var index = 0
  
  while index < ranges.count, let numberOfWeeks = ranges[index].numberOfWeeks, temp >= numberOfWeeks {
    temp -= numberOfWeeks
    index += 1
  }
  
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = utcTimeZone

  let result = calendar.date(byAdding: .day, value: temp * 7, to: calendar.startOfDay(for:  ranges[index].start))!
  
  for specialDate in specialDates {
    if specialDate.start == result {
      return specialDate.end
    }
  }
  
  return calendar.date(byAdding: .day, value: 6, to: result)!
  
}
public func newChartDate(localDate:Date, year:Int) -> Date? {

  let formatter = DateFormatter()

  let components = formatter.calendar.dateComponents([.year, .month, .day, .dayOfYear], from: localDate)
  
  let month = components.month!
  
  let isLeap = isLeapYear(year)

  var dayOffset = components.dayOfYear! - 1
  
  if isLeapYear(components.year!) {
    
    if !isLeap {
      if month > 2 {
        dayOffset -= 1
      }
      else if month == 2 && components.day! == 29 {
        dayOffset -= 1
      }
    }
    
  }
  else if isLeap && month > 2 {
    dayOffset += 1
  }
  
  let dateFormatter = ISO8601DateFormatter()
  dateFormatter.timeZone = utcTimeZone

  let newBase = dateFormatter.date(from:"\(year)-01-01T00:00:00Z")!
  
  let minDate = dateFormatter.date(from:"1952-11-13T00:00:00Z")!

  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = utcTimeZone

  let newDate = calendar.date(byAdding: .day, value: dayOffset, to: newBase)!
  
  let maxDate = chartEndDate(chartNumber: lastPublishedChart())!
  
  return newDate < minDate ? nil : newDate > maxDate ? nil : newDate
  
}

public func lastPublishedChart() -> Int {

  let date = normalizeDate(localDate: Date())
  
  var chartNumber = chartNumber(date: date)!
  
  if chartEndDate(chartNumber: chartNumber)! >= date {
    chartNumber -= 1
  }
  
  return chartNumber
  
}

public func lastPublishedAlbumChart() -> Int {

  let date = normalizeDate(localDate: Date())
  
  var chartNumber = albumChartNumber(date: date)!
  
  if albumChartEndDate(chartNumber: chartNumber)! >= date {
    chartNumber -= 1
  }
  
  return chartNumber
  
}

public func normalizeDate(localDate:Date) -> Date {
  
  let formatter = DateFormatter()

  let components = formatter.calendar.dateComponents([.year, .month, .day], from: localDate)
  
  let dateFormatter = ISO8601DateFormatter()
  dateFormatter.timeZone = utcTimeZone

  return dateFormatter.date(from:"\(components.year!)-\(components.month!)-\(components.day!)T00:00:00Z")!

}
