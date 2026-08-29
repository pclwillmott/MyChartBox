//
//  Programme.swift
//  MyChartBox
//
//  Created by Paul Willmott on 25/07/2020.
//  Copyright © 2020 Paul Willmott. All rights reserved.
//

import Foundation

public enum ProgrammeMode {
  case all
  case maxRuntime
  case targetTime
}

public class Programme : NSObject {

  // MARK: Constructors

  // At this point the chart should be known to be downloaded and correct.
  init(chartType:ChartType, chartNumber:Int, minPosition:Int) {
    
    self.chartType = chartType
    
    self.chartNumber = chartNumber

    self.calendar = Calendar.init(identifier: Calendar.Identifier.gregorian)

    super.init()
    
    calendar.timeZone = utcTimeZone
    
    dateFormatter.calendar = calendar
    dateFormatter.dateStyle = .medium
    dateFormatter.timeStyle = .none
    dateFormatter.timeZone = utcTimeZone

    let conn = Database.getConnection()
     
    let shouldClose = conn.state != .Open
      
    if shouldClose {
      _ = conn.open()
    }
      
    let cmd = conn.createCommand()
    
    let minimumPosition = minPosition < 0 ? 100 : minPosition
    
    if minPosition == -1 {
      programmeMode = .maxRuntime
    }
    else if minPosition == -2 {
      programmeMode = .targetTime
    }
    else {
      programmeMode = .all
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

      if chartType == .singles {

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
  
  private var programmeMode : ProgrammeMode = .all
  
  private var calendar : Calendar
  
  private let dateFormatter = DateFormatter()

  
  // MARK: Public Properties
  
  public var chartType : ChartType
  
  public var chartNumber : Int
  
  public var dateOfChart : Date {
    chartPublishDate2(chartType: chartType, chartNumber: chartNumber)!
  }
  
  public var startDate : Date {
    chartStartDate2(chartType: chartType, chartNumber: chartNumber)!
  }
  
  public var endDate : Date {
    chartEndDate2(chartType: chartType, chartNumber: chartNumber)!
  }
  
  public var chartDates : String {
    ("\(dateFormatter.string(from: startDate)) - \(dateFormatter.string(from: endDate)) (#\(chartNumber))").uppercased()
  }
  
  public var isDecember : Bool {
    calendar.component(Calendar.Component.month, from: Date()) == 12
  }

  public var chartEntries : [ChartEntry] = []
  
  public var dateString : String {
      
    "\(calendar.component(Calendar.Component.day, from: dateOfChart))  \(dateFormatter.monthSymbols[calendar.component(Calendar.Component.month, from: dateOfChart)-1]) \(calendar.component(Calendar.Component.year, from: dateOfChart))"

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
  
}
