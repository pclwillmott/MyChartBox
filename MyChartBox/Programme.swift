//
//  Programme.swift
//  MyChartBox
//
//  Created by Paul Willmott on 25/07/2020.
//  Copyright © 2020 Paul Willmott. All rights reserved.
//

import Foundation

public enum ProgrammeMode {
  case All
  case MaxRuntime
  case TargetTime
}

public class Programme : NSObject {

  // MARK: Constructors

  init(isSinglesMode:Bool, date:Date, minPosition:Int) {
    
    self.chartType = isSinglesMode ? .singles : .albums

    self.chartNumb = isSinglesMode ? chartNumber(date: date)! : albumChartNumber(date: date)!
    
    dateOfChart = isSinglesMode ? chartPublishDate(chartNumber: chartNumb)! : albumChartPublishDate(chartNumber: chartNumb)!
    
    super.init()
    
    // Download chart if not already cached. Charts are cached to avoid
    // unnecessary downloads, and to allow offline operation.
    
    /*
    if entryCount(chartType:chartType, date: dateOfChart) == 0 {
      getChart(chartType: chartType, date: dateOfChart)
    }
    */
    
    if entryCount(chartType:self.chartType, date: dateOfChart) == 0 {
      print("no chart found")
      return
    }

    let conn = Database.getConnection()
     
    let shouldClose = conn.state != .Open
      
    if shouldClose {
      _ = conn.open()
    }
      
    let cmd = conn.createCommand()
    
    let minimumPosition = minPosition < 0 ? 100 : minPosition
    
    if minPosition == -1 {
      programmeMode = .MaxRuntime
    }
    else if minPosition == -2 {
      programmeMode = .TargetTime
    }
    else {
      programmeMode = .All
    }
    
    cmd.commandText =
      "SELECT " + ChartEntry.columnNames + " " +
      "FROM [\(TABLE.CHART_ENTRY)] " +
      "WHERE [\(CHART_ENTRY.CHART_DATE)] = @\(CHART_ENTRY.CHART_DATE) AND " +
      "[\(CHART_ENTRY.CHART_ID)] = @\(CHART_ENTRY.CHART_ID) AND " +
      "CAST([\(CHART_ENTRY.POSITION)] AS INTEGER) <= \(minimumPosition) " +
      "ORDER BY CAST(\(CHART_ENTRY.POSITION) AS INTEGER)"

    cmd.parameters.addWithValue(key: "@\(CHART_ENTRY.CHART_DATE)", value: dateOfChart)
    cmd.parameters.addWithValue(key: "@\(CHART_ENTRY.CHART_ID)", value: chartType.rawValue)

    if let reader = cmd.executeReader() {

      if isSinglesMode {

        while reader.read() {

          let masterEntry = ChartEntry(reader:reader)
          var index = 0
          for _ in masterEntry.chartListing.sides {
            let entry = ChartEntry(reader:reader)
            entry.index = index
            chartEntries.append(entry)
            index += 1
          }
          
        }
        
      }
      else {
        while reader.read() {
          let masterEntry = ChartEntry(reader:reader)
          chartEntries.append(masterEntry)
        }
      }
      reader.close()
          
    }
     
    if shouldClose {
      conn.close()
    }

  }

  // MARK: Private Properties
  
  private var programmeMode : ProgrammeMode = .All
  
  // MARK: Public Properties
  
  public var chartEntries = [ChartEntry]()
  
  public var dateOfChart : Date
  
  public var chartNumb : Int
  
  public var chartType : ChartType
  
  public var dateString : String {
    get {
      
      var calendar = Calendar.init(identifier: Calendar.Identifier.gregorian)
      calendar.timeZone = utcTimeZone
      
      let df = DateFormatter()
      df.calendar = calendar
      df.timeZone = utcTimeZone

      return
        "\(calendar.component(Calendar.Component.day, from: dateOfChart))  \(df.monthSymbols[calendar.component(Calendar.Component.month, from: dateOfChart)-1]) \(calendar.component(Calendar.Component.year, from: dateOfChart))"
    }
  }
  
  // Total running time of tracks in milliseconds of completed tracks
  public func runningTime(nowPlayingIndex:Int) -> Int {
    
    var time : Int = 0

    var index = chartEntries.count - 1
    
    while index > nowPlayingIndex {
      let entry = chartEntries[index]
      if let track = entry.bestTrack {
        time += track.mediaItem.totalTime
      }
      index -= 1
    }
    
    return time
  }
  

  public var isDecember : Bool {
    get {
      
      var calendar = Calendar.init(identifier: Calendar.Identifier.gregorian)
      
      calendar.timeZone = utcTimeZone
      
      let month = calendar.component(Calendar.Component.month, from: Date())
      
      return month == 12
      
    }
  }

  public var chartDates : String {
      
    var calendar = Calendar.init(identifier: Calendar.Identifier.gregorian)
    calendar.timeZone = utcTimeZone
    
    let df = DateFormatter()
    df.calendar = calendar
    df.dateStyle = .medium
    df.timeStyle = .none
    df.timeZone = utcTimeZone

    let startDate = chartType == .singles ? chartStartDate(chartNumber: chartNumb)! : albumChartStartDate(chartNumber: chartNumb)!
    
    let endDate = chartType == .singles ? chartEndDate(chartNumber: chartNumb)! : albumChartEndDate(chartNumber: chartNumb)!
    
    return ("\(df.string(from: startDate)) - \(df.string(from: endDate)) (#\(chartNumb))").uppercased()
    
  }
  
}
