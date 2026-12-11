// -----------------------------------------------------------------------------
// ChartParser.swift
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
//     19/08/2026  Paul Willmott - ChartParser.swift created
// -----------------------------------------------------------------------------

import Foundation

public class NewChartEntry {
  
  // MARK: Constructors
  
  // MARK: Public Properties
  
  public var chartType       : ChartType?
  public var dataArtist      : String?
  public var dataTitle       : String?
  public var label           : String?
  public var catalogueNumber : String = ""
  public var chartDate       : Date?
  public var position        : Int?
  public var lastPosition    : String?
  public var highestPosition : String?
  public var weeksOnChart    : String?
  public var artistIDNumber  : String?
  public var artistIDName    : String?
  public var songIDName      : String?
  public var firstChartDate  : Date?
  public var historyChartPosition : [Int] = []
  public var historyChartDate : [Date] = []
  public var historyNumberOfWeeks : [Int] = []
  
  private func normalize(name:String) -> String {
    
    var temp = name.lowercased()
    
    let notAllowed : Set<Character> = ["(", ")","\'", "/", "*", "."]
    
    for char in notAllowed {
      temp = temp.replacingOccurrences(of: "\(char)", with: "")
    }
    
    temp = temp.replacingOccurrences(of: " ", with: "-")

    temp = temp.replacingOccurrences(of: "&", with: "and")

    return temp

  }
  
  public var calcArtistIDName : String? {
    
    guard let dataArtist else {
      return nil
    }
    
    return normalize(name: dataArtist)
    
  }
  
  public var calcSongIDName : String? {
    
    guard let calcArtistIDName, let dataTitle else {
      return nil
    }
    
    var temp = calcArtistIDName
    
    temp = temp.replacingOccurrences(of: "-and-", with: "-")
    
    return temp + "-" + normalize(name: dataTitle)
    
  }
  
  public var isComplete : Bool {
    
    if lastPosition == nil {
      lastPosition = "New"
    }
    
    if firstChartDate != historyChartDate[0] {
      firstChartDate = historyChartDate[0]
    }

    return chartType != nil && (dataArtist != nil) && dataTitle != nil && label != nil && /* catalogueNumber != nil && */ chartDate != nil && position != nil /* && lastPosition != nil */ && highestPosition != nil && weeksOnChart != nil && artistIDName != nil /* && artistIDNumber != nil */ && songIDName != nil && firstChartDate != nil
    
  }

}

public protocol ChartParserDelegate {
  func chartParseStarted()
  func chartParseCompleted()
  func chartParseAborted()
  func newChartEntry()
  func chartItemFound(chartItemType:ChartItemType, item:String)
}

public class ParserDelegate : ChartParserDelegate {
  
  public var chart : [NewChartEntry] = []
  
  public var chartType : ChartType? {
    chart.isEmpty ? nil : chart[0].chartType
  }
  
  var positions : Set<Int> = []
  
  var maxPosition : Int = 0

  var chartEntry : NewChartEntry?
  
  let dateFormatter = DateFormatter()

  public var allOK = false
  
  public func newChartEntry() {
    chartEntry = NewChartEntry()
    chart.append(chartEntry!)
  }
  
  public func chartItemFound(chartItemType: ChartItemType, item: String) {
    
    switch chartItemType {
    case .chartType:
      chartEntry?.chartType = item == "Singles" ? .singles : .albums
    case .dataArtist:
      chartEntry?.dataArtist = item
    case .dataTitle:
      chartEntry?.dataTitle = item
    case .label:
      chartEntry?.label = item
    case .catalogueNumber:
      chartEntry?.catalogueNumber = item
    case .chartDate:
      dateFormatter.dateFormat = "yyyyMMdd"
      if let date = dateFormatter.date(from:item) {
        chartEntry?.chartDate = date
      }
      else {
        dateFormatter.dateFormat = "dd/MM/yyyy"
        if let date = dateFormatter.date(from:item) {
          chartEntry?.chartDate = date
        }

      }
    case .position:
      chartEntry?.position = Int(item)
      if let position = chartEntry?.position {
        positions.insert(position)
        maxPosition = max(maxPosition, position)
      }
    case .lastPosition:
      chartEntry?.lastPosition = item
    case .highestPosition:
      chartEntry?.highestPosition = item
    case .weeksOnChart:
      chartEntry?.weeksOnChart = item
    case .artistIDNumber:
      chartEntry?.artistIDNumber = item
    case .artistIDName:
      chartEntry?.artistIDName = item
    case .songIDName:
      chartEntry?.songIDName = item
    case .firstChartDate:
      dateFormatter.dateFormat = "yyyy-MM-dd"
      if let date = dateFormatter.date(from:item) {
        chartEntry?.firstChartDate = date
      }
    case .historyChartPosition:
      if let position = Int(item) {
        chartEntry?.historyChartPosition.append(position)
      }
    case .historyChartDate:
      dateFormatter.dateFormat = "yyyyMMdd"
      if let date = dateFormatter.date(from:item) {
        chartEntry?.historyChartDate.append(date)
      }
    case .historyNumberOfWeeks:
      if let weeks = Int(item) {
        chartEntry?.historyNumberOfWeeks.append(weeks)
      }
    }
    
  }
  
  public func chartParseStarted() {
    dateFormatter.timeZone = utcTimeZone
//    print("Parse Started")
  }
  
  private var goodMessage = ""
  private var badMessage = ""
  
  public var alertMessage : String {
    allOK ? goodMessage : badMessage
  }
  
  public func chartParseCompleted() {
    
//    print("Parse Completed")
    
    allOK = !chart.isEmpty
    
    if !allOK {
      badMessage = "No chart entries found."
      return
    }
    
    var test : Set<Int> = []
    for index in 1...maxPosition {
      test.insert(index)
    }
    
    allOK = allOK && positions == test
    
    if !allOK {
      badMessage = "Entries for the following chart positions are missing: \(test.subtracting(positions))."
      return
      // 3 August 2023 - 9 August 2023 #52 Missing -> #52 is 'Enough Is Enough' by Post Malone.
      // 11 Aug 2023 #91 missing
   //   allOK = true
    }

    if let chartType = chart[0].chartType, let chartDate = chart[0].chartDate, let chartNumber = chartNumber2(chartType: chartType, date: chartDate), let position = maxPosition2(chartType: chartType, chartNumber: chartNumber) {
      
      allOK = allOK && position == maxPosition
      
      if !allOK {
        badMessage = "The chart entry for the last position was not position \(position)."
        return
      }
      
    }
    
    for chartEntry in chart {
      
      allOK = allOK && chartEntry.isComplete
      
      if !chartEntry.isComplete {
        
        var items : [String] = []
        
        if chartEntry.chartType == nil {
          items.append("Chart Type")
        }
        if chartEntry.dataArtist == nil {
          items.append("Artist Name")
        }
        if chartEntry.dataTitle == nil {
          items.append("Song Title")
        }
        if chartEntry.label == nil {
          items.append("Label Name")
        }
//        if chartEntry.catalogueNumber == nil {
//          items.append("Catalogue Number")
//        }
        if chartEntry.chartDate == nil {
          items.append("Chart Date")
        }
        if chartEntry.position == nil {
          items.append("Position")
        }
        if chartEntry.highestPosition == nil {
          items.append("Highest Position")
        }
        if chartEntry.weeksOnChart == nil {
          items.append("Weeks On Chart")
        }
//        if chartEntry.artistIDNumber == nil {
//          items.append("Artist ID Number")
//        }
        if chartEntry.artistIDName == nil {
          items.append("Artist ID Name")
        }
        if chartEntry.songIDName == nil {
          items.append("Song ID Name")
        }
        if chartEntry.firstChartDate == nil {
          items.append("First Chart Date")
        }
        var list = ""
        for item in items {
          list += "\(item), "
        }
        list.removeLast(2)
        badMessage = "A chart entry is missing the following data: \(list)"
        
        print("chartType:       \(chartEntry.chartType)")
        print("dataArtist:      \(chartEntry.dataArtist)")
        print("dataTitle:       \(chartEntry.dataTitle)")
        print("label:           \(chartEntry.label)")
        print("catalogueNumber: \(chartEntry.catalogueNumber)")
        print("chartDate:       \(chartEntry.chartDate)")
        print("position:        \(chartEntry.position)")
        print("lastPosition:    \(chartEntry.lastPosition)")
        print("highestPosition: \(chartEntry.highestPosition)")
        print("weeksOnChart:    \(chartEntry.weeksOnChart)")
        print("artistIDNumber:  \(chartEntry.artistIDNumber)")
        print("artistIDName:    \(chartEntry.artistIDName)")
        print("songIDName:      \(chartEntry.songIDName)")
        print("firstChartDate:  \(chartEntry.firstChartDate)\n")
         
        return
      }
      else {
        
        print("dataArtist:      \(chartEntry.dataArtist)")
        print("dataTitle:       \(chartEntry.dataTitle)")
/*
        if chartEntry.historyChartPosition.count == chartEntry.historyChartDate.count {
          for index in 0..<chartEntry.historyChartDate.count {
            print("\(chartEntry.historyChartDate[index]) \(chartEntry.historyChartPosition[index])")
          }
        }
        else {
          print("error")
          return
        }
 */
        
        var index = 0
        
        var lastPos = "New"
        var highest = 9999
        var weeksOnChart = 0
        var lastChartNumber = -1

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = utcTimeZone

        for weeks in chartEntry.historyNumberOfWeeks {
          
 //         print("\(weeks) \(weeks == 1 ? "Week" : "Weeks")")
          
          var chartIndex = chartNumber2(chartType: .singles, date: chartEntry.historyChartDate[index])!

          var donotchange = false

          let testDate = chartEntry.historyChartDate[index]
          
          if chartPublishDate2(chartType: .singles, chartNumber: chartNumber2(chartType: .singles, date: testDate)!) != testDate {
            print("*** FAILURE ***")
          }
          
          if chartIndex < lastChartNumber {
            donotchange = true
            if weeks > 1 {
              let nextYear = calendar.date(byAdding: .year, value: 1, to: chartEntry.historyChartDate[index])
              chartIndex = chartNumber2(chartType: .singles, date: chartEntry.historyChartDate[index + 1])! - 1
              print("\(chartEntry.historyChartDate[index]) \(nextYear) \(chartPublishDate2(chartType: .singles, chartNumber: chartIndex))")
            }
            else {


              print("error: 4 - Single Week bad chart date")
              return
            }
          }
          
          for week in 1...weeks {
            weeksOnChart += 1
            highest = min(highest, chartEntry.historyChartPosition[index])
            if chartIndex != chartNumber2(chartType: .singles, date: chartEntry.historyChartDate[index])! {
              if week != 1 && !donotchange {
                chartEntry.historyChartDate[index] = chartPublishDate2(chartType: .singles, chartNumber: chartIndex)!
              }
         //     print("error 3: \(chartIndex) \(chartEntry.historyChartDate[index])  \(chartPublishDate2(chartType: .singles, chartNumber: chartIndex)!)")
         //     return
            }
            if chartIndex != chartNumber2(chartType: .singles, date: chartEntry.historyChartDate[index])! {
              print("error 3: \(chartIndex) \(chartEntry.historyChartDate[index])  \(chartPublishDate2(chartType: .singles, chartNumber: chartIndex)!)")
         //     return
            }
            if chartIndex != chartNumber2(chartType: .singles, date: chartEntry.historyChartDate[index])! {
              if week == 1 {
                chartEntry.historyChartDate[index] = chartPublishDate2(chartType: .singles, chartNumber: chartIndex)!
              }
              print("error 3: \(chartIndex) \(chartEntry.historyChartDate[index])  \(chartPublishDate2(chartType: .singles, chartNumber: chartIndex)!)")
         //     return
            }
            chartIndex += 1
  //          print("  \(chartEntry.historyChartDate[index]) \(chartEntry.historyChartPosition[index]) \(chartNumber2(chartType: .singles, date: chartEntry.historyChartDate[index])!) \(lastPos) \(highest) \(weeksOnChart)")
            lastPos = "\(chartEntry.historyChartPosition[index])"
            index += 1
          }
          lastPos = "Re"
          
          lastChartNumber = chartIndex
        }
        if index != chartEntry.historyChartPosition.count {
          print("error 2 \(index) \(chartEntry.historyChartPosition.count)")
          return
        }
        if index != chartEntry.historyChartDate.count {
          print("error 1 \(index) \(chartEntry.historyChartDate.count)")
          return
        }

         
        
        
 //       if chartEntry.artistIDName != chartEntry.calcArtistIDName || chartEntry.songIDName != chartEntry.calcSongIDName {
        if false {
          print("chartType:        \(chartEntry.chartType)")
          print("dataArtist:       \(chartEntry.dataArtist)")
          print("dataTitle:        \(chartEntry.dataTitle)")
          print("label:            \(chartEntry.label)")
          print("catalogueNumber:  \(chartEntry.catalogueNumber)")
          print("chartDate:        \(chartEntry.chartDate)")
          print("position:         \(chartEntry.position)")
          print("lastPosition:     \(chartEntry.lastPosition)")
          print("highestPosition:  \(chartEntry.highestPosition)")
          print("weeksOnChart:     \(chartEntry.weeksOnChart)")
          print("artistIDNumber:   \(chartEntry.artistIDNumber)")
          print("artistIDName:     \(chartEntry.artistIDName)")
          print("calcArtistIDName: \(chartEntry.calcArtistIDName)")
          print("songIDName:       \(chartEntry.songIDName)")
          print("calcSongIDName:   \(chartEntry.calcSongIDName)")
          print("firstChartDate:   \(chartEntry.firstChartDate)\n")
        }
      }
    }
    
    let chartType = chart[0].chartType!
    
    goodMessage = chartType == .singles ? "UK Singles Chart " : "UK Albums Chart \n\n"
    
    let chartDate = chart[0].chartDate!
    
    let chartNumber = chartNumber2(chartType: chartType, date: chartDate)!
    
    goodMessage += "\(chartDates(chartType: chartType, chartNumber: chartNumber))"
    
  }
  
  public func chartParseAborted() {
//    print("Parse Aborted")
  }
  
}

public class ChartParser {
  
  // MARK: Constructors
  
  // MARK: Public Properties
  
  public var delegate : ChartParserDelegate?
  
  public func parse(path:String) {
    
    let cribs : [(chartItemType:ChartItemType, start:String, end:String, end2:String?)] = [
      (.songIDName, "href=\"https://www.officialcharts.com/songs/", "/\"", nil),
      (.dataTitle, "data-title=\"", "\"", nil),
      (.dataTitle, "</span><!----><span>", "</span></a><br>", nil),
      (.dataTitle, "class=\"chart-name font-bold inline-block\"><!----><span class=\"movement-icon\"></span><span>", "</span>", nil),
      (.dataTitle, "class=\"chart-name font-bold inline-block\"><!----><span class=\"movement-icon movement-up\"></span><span>", "</span>", nil),
      (.dataTitle, "class=\"chart-name font-bold inline-block\"><!----><span class=\"movement-icon movement-down\"></span><span>", "</span>", nil),
      (.dataTitle, "class=\"chart-name font-bold inline-block\"><!----><!----><span>", "</span>", nil),
      (.dataArtist, "data-artist=\"", "\"", nil),
      (.dataArtist, "class=\"chart-artist text-lg inline-block\"><span>", "</span>", nil),
      (.lastPosition, "title=\"Last week\">LW: <span class=\"text-brand-pink font-bold\">", "</span>", nil),
      (.lastPosition, "title=\"Last week\">LW: <span class=\"text-brand-cobalt font-bold\">", "</span>", nil),
      (.highestPosition, "Peak: <span class=\"text-brand-cobalt font-bold\">", "</span>", nil),
      (.weeksOnChart, "Weeks: <span class=\"text-brand-pink font-bold\">", "</span>", nil),
      (.label, "<span>Label</span><span class=\"text-lg text-brand-cobalt\">", "</span>", nil),
      (.catalogueNumber, "<span>Catalogue number</span><span class=\"text-lg text-brand-cobalt\">", "</span>", nil),
      (.firstChartDate, "<span>First Chart Date</span><span class=\"text-lg text-brand-cobalt\"><time class=\"date\" pubdate=\"\" datetime=\"", "\">", nil),
      (.artistIDNumber, "href=\"https://www.officialcharts.com/artist/", "\"", nil),
      (.position, "<span class=\"sr-only\">Number </span><strong>", "</strong>", nil),
 //     (.historyChartDate, "<time class=\"flex-grow sr-only\" datetime=\"", "\">", nil),
      (.historyChartPosition, "<span class=\"text-lg inline-block min-w-6\">", "</span>", nil),
      (.historyChartDate, "href=\"https://www.officialcharts.com/charts/singles-chart/", "/7501/\"", nil),
      (.historyNumberOfWeeks, "border-brand-pink\">", " week<span>s</span> - ", " week<!----> - "),
  //    "border-brand-pink\">1 week<!----> - "
      // 2 week<span>s</span> - 27
    ]
    
    var string = ""
    
    do {
      let temp = path.replacing("%20", with: " ")
      string = try String(contentsOfFile: temp, encoding: String.Encoding.utf8)
    }
    catch {
      delegate?.chartParseAborted()
      return
    }
    
    delegate?.chartParseStarted()
    
    let bits = string.split(separator: "data-item=\"item-")
    
//    let chartDate = lookFor(start: "Official Singles Chart<span class=\"sr-only\"> on ", end: "</span>", index: 0) ?? ""

    var bit = String(bits[0])
    
    
    var chartDate = lookFor(itemType: .chartDate, start: "<title>Official Singles Chart Top 100 on ", end: " | Official Charts</title>", bit:&bit)

    if chartDate == nil {
      chartDate = lookFor(itemType: .chartDate, start: "<link rel=\"canonical\" href=\"https://www.officialcharts.com/charts/singles-chart/", end: "/7501/\">", bit:&bit)
    }

    if chartDate == nil {
      chartDate = lookFor(itemType: .chartDate, start: "<meta name=\"title\" content=\"Official Singles Chart Top 100 on ", end: " | Official Charts\">", bit:&bit)
    }
    
    bit = String(bits[0])
    
    var chartType : String
    
    if let chartTitle = lookFor(itemType: .chartType, start: "<title>", end: "</title>", bit: &bit) {
      chartType = "Singles"
    }
    else {
      chartType = "Albums"
    }
    
    guard let chartDate else {
      print("missing chartDate")
      return
    }

    for position in 1 ..< bits.count {
      
      delegate?.newChartEntry()
      
      delegate?.chartItemFound(chartItemType: .chartDate, item: chartDate)
      
      delegate?.chartItemFound(chartItemType: .chartType, item: chartType)

      var bit = String(bits[position])
      
      for crib in cribs {

        while let item = lookFor(itemType: crib.chartItemType, start: crib.start, end: crib.end, end2: crib.end2, bit:&bit) {
          switch crib.chartItemType {
          case .artistIDNumber:
            let parts = item.split(separator: "/")
            if parts.count > 0 {
              if let _ = Int(String(parts[0])) {
                delegate?.chartItemFound(chartItemType: .artistIDNumber, item: String(parts[0]))
              }
              else {
                delegate?.chartItemFound(chartItemType: .artistIDName, item: String(parts[0]))
              }
            }
            if parts.count > 1 {
              delegate?.chartItemFound(chartItemType: .artistIDName, item: String(parts[1]))
            }
          default:
            delegate?.chartItemFound(chartItemType: crib.chartItemType, item: item)
          }
        }
      }
    }
    
    func lookFor(itemType:ChartItemType, start:String, end:String, end2:String? = nil, bit: inout String) -> String? {
      
      if let range = bit.range(of: start) {
        
        let startIndex = range.lowerBound
        
        let dataStart = bit.index(startIndex, offsetBy: start.count)
        
        let subStr = String(bit[dataStart...bit.index(before: bit.endIndex)])
        
        var result1 : String?
        var result2 : String?
        
        if let endIndex = subStr.range(of: end)?.lowerBound {
          result1 = String(subStr[subStr.startIndex..<endIndex])
        }

        if let end2, let endIndex = subStr.range(of: end2)?.lowerBound {
          result2 = String(subStr[subStr.startIndex..<endIndex])
        }
        
        var result : String?
        
        var endUsed : String?
        
        if let result1 {
          result = result1
          endUsed = end
        }
        
        if let result2 {
          if result == nil {
            result = result2
            endUsed = end2
          }
          else if let result1, result2.count < result1.count {
            result = result2
            endUsed = end2
          }
        }
        
        if result != nil, endUsed != nil {
          
          let endIndex = bit.index(startIndex, offsetBy: start.count + endUsed!.count + result!.count)
          
          bit.removeSubrange(startIndex...endIndex)
          
          result = result!.replacing("&amp;", with: "&")
          result = result!.replacing("&amp%3B", with: "&")
          result = result!.replacing("&#39;", with: "'")
          result = result!.replacing("<wbr>", with: "")
          
          return result!

        }
        
      }
      
      return nil

    }

    
    delegate?.chartParseCompleted()
    
  }
  
}
