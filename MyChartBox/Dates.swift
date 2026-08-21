//
//  Dates.swift
//  MyChartBox
//
//  Created by Paul Willmott on 12/07/2020.
//  Copyright © 2020 Paul Willmott. All rights reserved.
//

import Foundation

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

  var products : [String:Int] = [:]
  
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
      
      let productCount = products[item.artist!] ?? 0
      products[item.artist!] = productCount + 1
//      print(item.productType)
    }
    
    reader.close()
    
  }
  
  if shouldClose {
    conn.close()
  }
  
  for item in products {
    print("\(item.key) \(item.value)")
  }
  
  let parserDelegate = ParserDelegate()

  let parser = ChartParser()
  parser.delegate = parserDelegate
  parser.parse(path: "/Users/paul/Desktop/CHARTS/Official Singles Chart on 5_7_2015 _ Official Charts.txt")

  
  return result

}

private var singlesChartCounts : [Int:Int] = [:]
private var albumsChartCounts  : [Int:Int] = [:]

public func clearCounts(chartType:ChartType) {
  switch chartType {
  case .singles:
    singlesChartCounts.removeAll()
  case .albums:
    albumsChartCounts.removeAll()
  }
}

public func setupCounts(chartType:ChartType) {
  
  guard singlesChartCounts.isEmpty else {
    return
  }
  
  let conn = Database.getConnection()

  let shouldClose = conn.state != .Open
  if shouldClose {
    if conn.open() != .Open {
      return
    }
  }
  
  let cmd = conn.createCommand()
    
  cmd.commandText = "SELECT [\(CHART_ENTRY.CHART_DATE)], COUNT([\(CHART_ENTRY.CHART_ENTRY_ID)]) AS NUM FROM [\(TABLE.CHART_ENTRY)] WHERE [\(CHART_ENTRY.CHART_ID)] = @\(CHART_ENTRY.CHART_ID) GROUP BY [\(CHART_ENTRY.CHART_DATE)]"
  
  cmd.parameters.addWithValue(key: "@\(CHART_ENTRY.CHART_ID)", value: chartType.rawValue)

  if let reader = cmd.executeReader() {
    
    while reader.read() {
      
      var date : Date?
      
      if let d = reader.getDate(index: 0) {
        date = d
      }

      var count : Int?
      
      if let n = reader.getInt(index: 1) {
        count = n
      }
      
      if let date, let count {
        
        if let chartNumber = chartNumber2(chartType: chartType, date: date) {
          switch chartType {
          case .singles:
            singlesChartCounts[chartNumber] = count
          case .albums:
            albumsChartCounts[chartNumber] = count
          }
        }
        
      }
      
    }
    
    reader.close()
    
  }
  
  if shouldClose {
    conn.close()
  }
  
}

public func entryCount(chartType:ChartType, date:Date) -> Int {
  
  switch chartType {
    
  case .singles:
    
    if singlesChartCounts.isEmpty {
      setupCounts(chartType: chartType)
    }
    
    if let chartNumber = chartNumber2(chartType: chartType, date: date), let count = singlesChartCounts[chartNumber] {
      return count
    }
    
  case .albums:
    
    if albumsChartCounts.isEmpty {
      setupCounts(chartType: chartType)
    }
    
    if let chartNumber = chartNumber2(chartType: chartType, date: date), let count = albumsChartCounts[chartNumber] {
      return count
    }
    
  }
  
  return 0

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

public let utcTimeZone = TimeZone(identifier: "UTC")!

public func isLeapYear(_ year: Int) -> Bool {
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)
}

//private var ranges : [(start:Date, end:Date?, numberOfWeeks:Int?)] = []

/*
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
*/
private var ranges2 : [ChartType:[(start:Date, end:Date?, numberOfWeeks:Int?)]] = [:]

public func setRanges2() {

  guard ranges2.isEmpty else {
    return
  }
  
  let dateFormatter = ISO8601DateFormatter()
  dateFormatter.timeZone = utcTimeZone
  
  let _ranges : [ChartType:[(start:String, end:String?, numberOfWeeks:Int?)]] = [
    
    .singles :
      [
        ("1952-11-13T00:00:00Z", "1960-03-08T00:00:00Z", 382),
        ("1960-03-09T00:00:00Z", "1967-07-03T00:00:00Z", 382),
        ("1967-07-04T00:00:00Z", "1969-08-01T00:00:00Z", 109),
        ("1969-08-02T00:00:00Z", "2015-07-08T00:00:00Z", 2397),
        ("2015-07-09T00:00:00Z", nil, nil),
      ],
    .albums :
      [
        ("1956-07-21T00:00:00Z", "2015-07-08T00:00:00Z", 3077),
        ("2015-07-09T00:00:00Z", nil, nil),
      ],
  ]

  for (chart, ranges) in _ranges {

    var temp : [(start:Date, end:Date?, numberOfWeeks:Int?)] = []
    
    for range in ranges {
      
      let start =  dateFormatter.date(from:range.start)!
      
      var end : Date?
      if let rangeEnd = range.end {
        end =  dateFormatter.date(from:rangeEnd)
      }
      
      temp.append((start, end, range.numberOfWeeks))
      
    }
    
    ranges2[chart] = temp
    
  }
  
}

/*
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
*/

private var specialDates2 : [ChartType:[(start:Date, end:Date)]] = [:]

public func setSpecialDates2()
{

  guard specialDates2.isEmpty else {
    return
  }
  
  let dateFormatter = ISO8601DateFormatter()
  dateFormatter.timeZone = utcTimeZone
  
  let _specialDates : [ChartType:[(start:String, end:String)]] = [
    .singles:
      [
        ("1960-03-03T00:00:00Z", "1960-03-08T00:00:00Z"),
        ("1967-06-28T00:00:00Z", "1967-07-03T00:00:00Z"),
        ("1969-07-29T00:00:00Z", "1969-08-01T00:00:00Z"),
        ("2015-07-04T00:00:00Z", "2015-07-08T00:00:00Z"),
      ],
    .albums:
      [
        ("2015-07-04T00:00:00Z", "2015-07-08T00:00:00Z"),
      ],
  ]

  for (chart, specialDates) in _specialDates {
    
    var temp : [(start:Date, end:Date)] = []
    
    for specialDate in specialDates {
      let start =  dateFormatter.date(from:specialDate.start)!
      let end =  dateFormatter.date(from:specialDate.end)!
      temp.append((start, end))
    }
    
    specialDates2[chart] = temp
    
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
/*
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
*/
public func chartNumber2(chartType:ChartType, date:Date) -> Int? {
  
  setRanges2()
  
  guard let ranges = ranges2[chartType], date >= ranges[0].start else {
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
/*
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
*/
public func chartPublishDate2(chartType:ChartType, chartNumber:Int) -> Date? {
 
  setRanges2()
  
  guard let ranges = ranges2[chartType], chartNumber >= 0 else {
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
/*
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
*/
public func chartStartDate2(chartType:ChartType, chartNumber:Int) -> Date? {
  
  setRanges2()
  
  guard let ranges = ranges2[chartType], chartNumber >= 0 else {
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
/*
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
*/
public func chartEndDate2(chartType:ChartType, chartNumber:Int) -> Date? {
  
  setRanges2()
  setSpecialDates2()
  
  guard let ranges = ranges2[chartType], let specialDates = specialDates2[chartType], chartNumber >= 0 else {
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

  let result = calendar.date(byAdding: .day, value: temp * 7, to: calendar.startOfDay(for:  ranges[index].start))!

   for specialDate in specialDates {
    if specialDate.start == result {
      return specialDate.end
    }
  }
  
  
  return calendar.date(byAdding: .day, value: 6, to: result)!
  
}
/*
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
 */

public func newChartDate(chartType:ChartType, localDate:Date, year:Int) -> Date? {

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
  
  let minDate = dateFormatter.date(from:chartType == .singles ? "1952-11-13T00:00:00Z" : "1956-07-21T00:00:00Z")!

  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = utcTimeZone

  let newDate = calendar.date(byAdding: .day, value: dayOffset, to: newBase)!
  
  if newDate < minDate {
    return nil
  }
  
  if let lastChart = lastPublishedChart(chartType: chartType), let maxDate = chartEndDate2(chartType: chartType, chartNumber: lastChart), newDate > maxDate {
    return nil
  }
  
  return newDate
  
}

public func lastPublishedChart(chartType:ChartType) -> Int? {

  let date = normalizeDate(localDate: Date())
  
  if let chartNumber = chartNumber2(chartType: chartType, date: date) {
    
    if let endDate = chartEndDate2(chartType: chartType, chartNumber: chartNumber), endDate >= date {
      return chartNumber - 1
    }
    
    return chartNumber
    
  }
  
  return nil
  
}

public func normalizeDate(localDate:Date) -> Date {
  
  let formatter = DateFormatter()

  let components = formatter.calendar.dateComponents([.year, .month, .day], from: localDate)
  
  let dateFormatter = ISO8601DateFormatter()
  dateFormatter.timeZone = utcTimeZone

  return dateFormatter.date(from:"\(components.year!)-\(components.month!)-\(components.day!)T00:00:00Z")!

}

public func getDate(chartType:ChartType, pickerDate:Date) -> Date? {
  
  let shuffle = UserDefaults.standard.bool(forKey: DEFAULT.SHUFFLE)
  
  if shuffle {

    let shuffleFromKey = chartType == .singles ? DEFAULT.SHUFFLE_FROM : DEFAULT.ALBUM_SHUFFLE_FROM
    let shuffleToKey = chartType == .singles ? DEFAULT.SHUFFLE_TO : DEFAULT.ALBUM_SHUFFLE_TO
    
    let defaultMinYear = chartType == .singles ? 1952 : 1956

    let minYear = Int(UserDefaults.standard.string(forKey: shuffleFromKey) ?? "\(defaultMinYear)")!
    
    var calendar = Calendar.current
    calendar.timeZone = utcTimeZone
    
    var maxYear  = max(defaultMinYear, calendar.component(.year, from: Date()))
    
    let shuffleTo = UserDefaults.standard.string(forKey: shuffleToKey) ?? "TODAY"

    if shuffleTo != "TODAY", let t = Int(shuffleTo) {
      maxYear = t
    }
    
    if let playCount = PlayCount.chartPlayedLeast(baseDate: Date(), fromYear: minYear, toYear: maxYear, chartType: chartType), let newDate = chartPublishDate2(chartType: chartType, chartNumber: playCount.chartNumb) {
      
      playCount.incrementPlayCount()
      
      return newDate
      
    }


  }
  else if let chartNumber = chartNumber2(chartType: chartType, date: pickerDate), let newDate = chartPublishDate2(chartType: chartType, chartNumber: chartNumber) {
    
    return newDate
    
  }

  return nil

}

