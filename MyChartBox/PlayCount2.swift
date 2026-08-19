// -----------------------------------------------------------------------------
// PlayCount2.swift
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
//     17/08/2026  Paul Willmott - PlayCount2.swift created
// -----------------------------------------------------------------------------

import Foundation

class PlayCount2 : NSObject {
  
  public var chartNumb : Int
  public var playCount : Int
  public var chartId   : Int
  
  init(chartId:Int = 1, chartNumber:Int) {
    
    self.chartId = chartId
    
    self.chartNumb = chartNumber
    
    self.playCount = 0
    
    super.init()
    
    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
     
    if shouldClose {
       _ = conn.open()
    }
    
    var newRow = true
    
    let cmd = conn.createCommand()
     
    cmd.commandText = "SELECT [\(PLAY_COUNT.YEAR_NUMBER)], [\(PLAY_COUNT.PLAY_COUNT)] FROM [\(TABLE.PLAY_COUNT)] WHERE [\(PLAY_COUNT.YEAR_NUMBER)] = @\(PLAY_COUNT.YEAR_NUMBER) AND [\(PLAY_COUNT.CHART_ID)] = @\(PLAY_COUNT.CHART_ID)"
    
    cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.YEAR_NUMBER)", value: chartNumb)
    cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.CHART_ID)", value: chartId)

    if let reader = cmd.executeReader() {
         
      if reader.read() {
        if !reader.isDBNull(index: 1) {
          self.playCount = reader.getInt(index: 1)!
          newRow = false
        }
      }
         
      reader.close()
         
    }
    
    if newRow {
      
      cmd.commandText = "INSERT INTO [\(TABLE.PLAY_COUNT)] (" +
        "[\(PLAY_COUNT.YEAR_NUMBER)], [\(PLAY_COUNT.PLAY_COUNT)], [\(PLAY_COUNT.CHART_ID)]" +
      ") VALUES (" +
        "@\(PLAY_COUNT.YEAR_NUMBER), @\(PLAY_COUNT.PLAY_COUNT), @\(PLAY_COUNT.CHART_ID)" +
      ")"
      
      cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.YEAR_NUMBER)", value: chartNumb)
      cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.PLAY_COUNT)", value: playCount)
      cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.CHART_ID)", value: chartId)

      let _ = cmd.executeNonQuery()
      
    }
    
    if shouldClose {
      conn.close()
    }
    
  }
  
  public static func resetPlayCounts(chartId:Int = 1) {

    let commands = [
      "UPDATE [\(TABLE.PLAY_COUNT)] SET [\(PLAY_COUNT.PLAY_COUNT)] = 0 WHERE [\(PLAY_COUNT.CHART_ID)] = \(chartId)"
    ]
    
    Database.execute(commands: commands)
  }
  
  public func incrementPlayCount() {
    
    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
     
    if shouldClose {
       _ = conn.open()
    }
    
    let cmd = conn.createCommand()
     
    cmd.commandText = "UPDATE [\(TABLE.PLAY_COUNT)] SET " +
      "[\(PLAY_COUNT.PLAY_COUNT)] = @\(PLAY_COUNT.PLAY_COUNT) " +
      "WHERE [\(PLAY_COUNT.YEAR_NUMBER)] = @\(PLAY_COUNT.YEAR_NUMBER) AND " +
      "[\(PLAY_COUNT.CHART_ID)] = @\(PLAY_COUNT.CHART_ID)"
    
    self.playCount += 1
      
    cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.YEAR_NUMBER)", value: chartNumb)
    cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.PLAY_COUNT)", value: playCount)
    cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.CHART_ID)", value: chartId)

    let _ = cmd.executeNonQuery()
      
    if shouldClose {
      conn.close()
    }

  }
  
  public static func chartPlayedLeast(baseDate:Date, fromYear:Int, toYear:Int, chartId:Int = 1) -> PlayCount2? {
    
    var candidates : [PlayCount2] = []
    
    var minValue = Int.max
    
    for year in fromYear ... toYear {
      if let testDate = newChartDate(localDate: baseDate, year: year), let number = chartNumber(date: testDate) {
        let playCount = PlayCount2(chartId: chartId, chartNumber: number)
        candidates.append(playCount)
        minValue = min(minValue, playCount.playCount)
      }
    } *********** WHAT ABOUT ALBUMBS
    
    var index = 0
    
    while index < candidates.count {
      if candidates[index].playCount != minValue {
        candidates.remove(at: index)
      }
      else {
        index += 1
      }
    }
    
    candidates.shuffle()
    
    for candidate in candidates {
      if let date = chartPublishDate(chartNumber: candidate.chartNumb), entryCount(chartType: ChartType(rawValue: chartId)!, date: date) > 0 {
        return candidate
      }
    }
    
    return nil
    
  }
  
  public static var ColumnNames : String {
    get {
      return "[\(PLAY_COUNT.YEAR_NUMBER)], [\(PLAY_COUNT.PLAY_COUNT)], [\(PLAY_COUNT.CHART_ID)]"
    }
  }
    
}
