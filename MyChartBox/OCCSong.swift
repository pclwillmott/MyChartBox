// -----------------------------------------------------------------------------
// OCCSong.swift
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
//     12/12/2026  Paul Willmott - OCCSong.swift created
// -----------------------------------------------------------------------------

import Foundation

public class OCCSong {
  
  // MARK: Constructors
  
  init?(reader:SqliteDataReader) {
    guard decode(sqliteDataReader: reader) else {
      return nil
    }
  }
  
  init?(occSongId:Int) {
    
    var success = false
    
    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
     
    if shouldClose {
       _ = conn.open()
    }
     
    let cmd = conn.createCommand()
     
    cmd.commandText = "SELECT " + OCCSong.columnNames + " FROM [\(TABLE.OCC_SONG)] " +
    "WHERE [\(OCC_SONG.OCC_SONG_ID)] = @\(OCC_SONG.OCC_SONG_ID)"

    cmd.parameters.addWithValue(key: "@\(OCC_SONG.OCC_SONG_ID)", value: occSongId)
    
    if let reader = cmd.executeReader() {
      
      success = reader.read() && decode(sqliteDataReader: reader)
         
      reader.close()
         
    }
    
    if shouldClose {
      conn.close()
    }
    
    if !success {
      return nil
    }

  }
  
  init(chartId:ChartType, occSongName:String, occArtistId:Int) {
 
    self._occSongId = -1
    self._chartId = chartId
    self._occArtistId = occArtistId

    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
     
    if shouldClose {
       _ = conn.open()
    }
     
    let cmd = conn.createCommand()
     
    cmd.commandText = "SELECT " + OCCSong.columnNames + " FROM [\(TABLE.OCC_SONG)] " +
    "WHERE [\(OCC_SONG.CHART_ID)] = @\(OCC_SONG.CHART_ID) AND " +
          "[\(OCC_SONG.OCC_SONG_NAME)] = @\(OCC_SONG.OCC_SONG_NAME) AND " +
          "[\(OCC_SONG.OCC_ARTIST_ID)] = @\(OCC_SONG.OCC_ARTIST_ID)"

    cmd.parameters.addWithValue(key: "@\(OCC_SONG.CHART_ID)", value: chartId.rawValue)
    cmd.parameters.addWithValue(key: "@\(OCC_SONG.OCC_SONG_NAME)", value: occSongName)
    cmd.parameters.addWithValue(key: "@\(OCC_SONG.OCC_ARTIST_ID)", value: occArtistId)

    if let reader = cmd.executeReader() {
         
      _ = reader.read() && decode(sqliteDataReader: reader)
         
      reader.close()
         
    }
    
    if _occSongId == -1 {
      save()
    }
       
    if shouldClose {
      conn.close()
    }

  }

  // MARK: Private Properties
  
  private var _occSongId : Int?
  
  private var _chartId : ChartType?

  private var _occSongName : String?

  private var _occArtistId : Int?

  // MARK: Public Properties

  public var occSongId : Int {
    _occSongId!
  }

  public var chartId : ChartType {
    _chartId!
  }

  public var occSongName : String {
    _occSongName!
  }
  
  public var occArtistId : Int {
    _occArtistId!
  }
  
  public var weeksInRuns : [Int]?
  
  public var firstChartDate : Date?
  
  public var chartNumbers : [Int]?
  
  public var positions : [Int]?
  
  public var filePath : String?
  
  // MARK: Private Methods
  
  private func decode(sqliteDataReader:SqliteDataReader?) -> Bool {
    
    guard let reader = sqliteDataReader else {
      return false
    }
    
    _occSongId = reader.getInt(index: 0)!
    
    _chartId = ChartType(rawValue: reader.getInt(index: 1)!)
    
    _occSongName = reader.getString(index: 2)!
    
    _occArtistId = reader.getInt(index: 3)!
    
    weeksInRuns = reader.getIntArray(index: 4)
    
    firstChartDate = reader.getDate(index: 5)

    chartNumbers = reader.getIntArray(index: 6)
    
    positions = reader.getIntArray(index: 7)

    filePath = reader.getString(index: 8)

    return true
 
  }
  
  // MARK: Public Methods
  
  public func save() {
    
    var sql = ""
    
    if _occSongId == -1 {
      sql = "INSERT INTO [\(TABLE.OCC_SONG)] (" +
      "[\(OCC_SONG.OCC_SONG_ID)], " +
      "[\(OCC_SONG.CHART_ID)], " +
      "[\(OCC_SONG.OCC_SONG_NAME)], " +
      "[\(OCC_SONG.OCC_ARTIST_ID)], " +
      "[\(OCC_SONG.WEEKS_IN_RUNS)], " +
      "[\(OCC_SONG.FIRST_CHART_DATE)], " +
      "[\(OCC_SONG.CHART_NUMBERS)], " +
      "[\(OCC_SONG.POSITIONS)], " +
      "[\(OCC_SONG.FILE_PATH)]" +
      ") VALUES (" +
      "@\(OCC_SONG.OCC_SONG_ID), " +
      "@\(OCC_SONG.CHART_ID), " +
      "@\(OCC_SONG.OCC_SONG_NAME), " +
      "@\(OCC_SONG.OCC_ARTIST_ID), " +
      "@\(OCC_SONG.WEEKS_IN_RUNS), " +
      "@\(OCC_SONG.FIRST_CHART_DATE), " +
      "@\(OCC_SONG.CHART_NUMBERS), " +
      "@\(OCC_SONG.POSITIONS), " +
      "@\(OCC_SONG.FILE_PATH)" +
      ")"
      _occSongId = Database.nextCode(tableName: TABLE.OCC_SONG, primaryKey: OCC_SONG.OCC_SONG_ID)!
    }
    else {
      sql = "UPDATE [\(TABLE.OCC_SONG)] SET " +
      "[\(OCC_SONG.CHART_ID)] = @\(OCC_SONG.CHART_ID), " +
      "[\(OCC_SONG.OCC_SONG_NAME)] = @\(OCC_SONG.OCC_SONG_NAME), " +
      "[\(OCC_SONG.OCC_ARTIST_ID)] = @\(OCC_SONG.OCC_ARTIST_ID), " +
      "[\(OCC_SONG.WEEKS_IN_RUNS)] = @\(OCC_SONG.WEEKS_IN_RUNS), " +
      "[\(OCC_SONG.FIRST_CHART_DATE)] = @\(OCC_SONG.FIRST_CHART_DATE), " +
      "[\(OCC_SONG.CHART_NUMBERS)] = @\(OCC_SONG.CHART_NUMBERS), " +
      "[\(OCC_SONG.POSITIONS)] = @\(OCC_SONG.POSITIONS), " +
      "[\(OCC_SONG.FILE_PATH)] = @\(OCC_SONG.FILE_PATH) " +
      "WHERE [\(OCC_SONG.OCC_SONG_ID)] = @\(OCC_SONG.OCC_SONG_ID)"
    }

    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
     
    if shouldClose {
       _ = conn.open()
    }
     
    let cmd = conn.createCommand()
     
    cmd.commandText = sql
    
    cmd.parameters.addWithValue(key: "@\(OCC_SONG.OCC_SONG_ID)", value: occSongId)
    cmd.parameters.addWithValue(key: "@\(OCC_SONG.CHART_ID)", value: chartId.rawValue)
    cmd.parameters.addWithValue(key: "@\(OCC_SONG.OCC_SONG_NAME)", value: occSongName)
    cmd.parameters.addWithValue(key: "@\(OCC_SONG.OCC_ARTIST_ID)", value: occArtistId)
    cmd.parameters.addWithValue(key: "@\(OCC_SONG.WEEKS_IN_RUNS)", value: weeksInRuns)
    cmd.parameters.addWithValue(key: "@\(OCC_SONG.FIRST_CHART_DATE)", value: firstChartDate)
    cmd.parameters.addWithValue(key: "@\(OCC_SONG.CHART_NUMBERS)", value: chartNumbers)
    cmd.parameters.addWithValue(key: "@\(OCC_SONG.POSITIONS)", value: positions)
    cmd.parameters.addWithValue(key: "@\(OCC_SONG.FILE_PATH)", value: filePath)

    _ = cmd.executeNonQuery()

    if shouldClose {
      conn.close()
    }
    
  }

  // MARK: Class Properties
  
  public static var columnNames : String {
    "[\(OCC_SONG.OCC_SONG_ID)], " +
    "[\(OCC_SONG.CHART_ID)], " +
    "[\(OCC_SONG.OCC_SONG_NAME)], " +
    "[\(OCC_SONG.OCC_ARTIST_ID)], " +
    "[\(OCC_SONG.WEEKS_IN_RUNS)], " +
    "[\(OCC_SONG.FIRST_CHART_DATE)], " +
    "[\(OCC_SONG.CHART_NUMBERS)], " +
    "[\(OCC_SONG.POSITIONS)], " +
    "[\(OCC_SONG.FILE_PATH)]"
  }

}
