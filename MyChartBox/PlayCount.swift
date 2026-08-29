// -----------------------------------------------------------------------------
// PlayCount.swift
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

class PlayCount : NSObject {
  
  public var playCountId : Int
  public var chartType : ChartType
  public var chartNumber : Int
  public var playCount : Int
  
  init(chartType:ChartType, chartNumber:Int) {
    
    self.playCountId = -1
    
    self.chartType = chartType
    
    self.chartNumber = chartNumber
    
    self.playCount = 0
    
    super.init()
    
    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
     
    if shouldClose {
       _ = conn.open()
    }
    
    var newRow = true
    
    let cmd = conn.createCommand()
     
    cmd.commandText = "SELECT [\(PLAY_COUNT.PLAYCOUNT_ID)], [\(PLAY_COUNT.PLAY_COUNT)] FROM [\(TABLE.PLAY_COUNT)] WHERE [\(PLAY_COUNT.CHART_TYPE)] = @\(PLAY_COUNT.CHART_TYPE) AND [\(PLAY_COUNT.CHART_NUMBER)] = @\(PLAY_COUNT.CHART_NUMBER)"
    
    cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.CHART_TYPE)", value: chartType.rawValue)
    cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.CHART_NUMBER)", value: chartNumber)

    if let reader = cmd.executeReader() {
         
      if reader.read() {
        if !reader.isDBNull(index: 0) {
          self.playCountId = reader.getInt(index: 0)!
          newRow = false
        }
        if !reader.isDBNull(index: 1) {
          self.playCount = reader.getInt(index: 1)!
        }
      }
         
      reader.close()
         
    }
    
    if newRow {
      
      cmd.commandText = "INSERT INTO [\(TABLE.PLAY_COUNT)] (" +
        "[\(PLAY_COUNT.PLAYCOUNT_ID)], [\(PLAY_COUNT.CHART_TYPE)], [\(PLAY_COUNT.CHART_NUMBER)], [\(PLAY_COUNT.PLAY_COUNT)]" +
      ") VALUES (" +
        "@\(PLAY_COUNT.PLAYCOUNT_ID), @\(PLAY_COUNT.CHART_TYPE), @\(PLAY_COUNT.CHART_NUMBER), @\(PLAY_COUNT.PLAY_COUNT)" +
      ")"
      
      playCountId = Database.nextCode(tableName: TABLE.PLAY_COUNT, primaryKey: PLAY_COUNT.PLAYCOUNT_ID) ?? 1
      
      cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.PLAYCOUNT_ID)", value: playCountId)
      cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.CHART_TYPE)", value: chartType.rawValue)
      cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.CHART_NUMBER)", value: chartNumber)
      cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.PLAY_COUNT)", value: playCount)

      let _ = cmd.executeNonQuery()
      
    }
    
    if shouldClose {
      conn.close()
    }
    
  }
  
  public static func resetPlayCounts(chartType:ChartType) {

    let commands = [
      "UPDATE [\(TABLE.PLAY_COUNT)] SET [\(PLAY_COUNT.PLAY_COUNT)] = 0 WHERE [\(PLAY_COUNT.CHART_TYPE)] = \(chartType.rawValue)"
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
      "WHERE [\(PLAY_COUNT.CHART_TYPE)] = @\(PLAY_COUNT.CHART_TYPE) AND " +
      "[\(PLAY_COUNT.CHART_NUMBER)] = @\(PLAY_COUNT.CHART_NUMBER)"
    
    self.playCount += 1
      
    cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.CHART_TYPE)", value: chartType.rawValue)
    cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.CHART_NUMBER)", value: chartNumber)
    cmd.parameters.addWithValue(key: "@\(PLAY_COUNT.PLAY_COUNT)", value: playCount)

    let _ = cmd.executeNonQuery()
      
    if shouldClose {
      conn.close()
    }

  }
  
  public static func chartPlayedLeast(baseDate:Date, fromYear:Int, toYear:Int, chartType:ChartType) -> PlayCount? {
    
    var candidates : [PlayCount] = []
    
    var minValue = Int.max
    
    for year in fromYear ... toYear {
      if let testDate = newChartDate(chartType: chartType, localDate: baseDate, year: year), let number = chartNumber2(chartType: chartType, date: testDate) {
        let playCount = PlayCount(chartType: chartType, chartNumber: number)
        candidates.append(playCount)
        minValue = min(minValue, playCount.playCount)
      }
    } 
    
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
      if let date = chartPublishDate2(chartType: chartType, chartNumber: candidate.chartNumber), entryCount(chartType: chartType, date: date) > 0 {
        return candidate
      }
    }
    
    return nil
    
  }
  
}
