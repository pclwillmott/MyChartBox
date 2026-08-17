import Cocoa

import Foundation
import iTunesLibrary

var calendar = Calendar(identifier: .gregorian)
calendar.timeZone = TimeZone(identifier: "UTC")!

let dateFormatter = ISO8601DateFormatter()
dateFormatter.timeZone = TimeZone(identifier: "UTC")

let start =  dateFormatter.date(from:"1956-07-21T00:00:00Z")!

let end =  dateFormatter.date(from:"2015-07-04T00:00:00Z")!

let chartNum = albumChartNumber(date: start)!

print(albumChartStartDate(chartNumber: chartNum)!)
print(albumChartPublishDate(chartNumber: chartNum)!)
print(albumChartEndDate(chartNumber: chartNum)!)
