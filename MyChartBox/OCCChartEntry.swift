// -----------------------------------------------------------------------------
// OCCChartEntry.swift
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
//     12/12/2026  Paul Willmott - OCCChartEntry.swift created
// -----------------------------------------------------------------------------

import Foundation

public class OCCChartEntry {
  
  // MARK: Constructors
  
  init?(reader:SqliteDataReader) {
    guard decode(sqliteDataReader: reader) else {
      return nil
    }
  }
  
  init(chartId:ChartType, chartArtist:String, chartTitle:String, chartNumber:Int, position:Int, subPosition:Int) {
    
    self._occChartEntryId = -1
    self._chartId = chartId
    self._chartArtist = chartArtist
    self._chartTitle = chartTitle
    self._chartNumber = chartNumber
    self._position = position
    self._subPosition = subPosition
    
    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
    
    if shouldClose {
      _ = conn.open()
    }
    
    let cmd = conn.createCommand()
    
    cmd.commandText = "SELECT " + OCCChartEntry.columnNames + " FROM [\(TABLE.OCC_CHART_ENTRY)] " +
    "WHERE [\(OCC_CHART_ENTRY.CHART_ID)] = @\(OCC_CHART_ENTRY.CHART_ID) AND " +
    "[\(OCC_CHART_ENTRY.CHART_ARTIST)] = @\(OCC_CHART_ENTRY.CHART_ARTIST) AND " +
    "[\(OCC_CHART_ENTRY.CHART_TITLE)] = @\(OCC_CHART_ENTRY.CHART_TITLE) AND " +
    "[\(OCC_CHART_ENTRY.CHART_NUMBER)] = @\(OCC_CHART_ENTRY.CHART_NUMBER) AND " +
    "[\(OCC_CHART_ENTRY.POSITION)] = @\(OCC_CHART_ENTRY.POSITION) AND " +
    "[\(OCC_CHART_ENTRY.SUB_POSITION)] = @\(OCC_CHART_ENTRY.SUB_POSITION)"
    
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.CHART_ID)", value: chartId.rawValue)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.CHART_ARTIST)", value: chartArtist)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.CHART_TITLE)", value: chartTitle)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.CHART_NUMBER)", value: chartNumber)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.POSITION)", value: position)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.SUB_POSITION)", value: subPosition)
    
    if let reader = cmd.executeReader() {
      
      _ = reader.read() && decode(sqliteDataReader: reader)
      
      reader.close()
      
    }
    
    if _occChartEntryId == -1 {
      save()
    }
    
    if shouldClose {
      conn.close()
    }
    
  }
  
  // MARK: Private Properties
  
  private var _occChartEntryId : Int?
  
  private var _chartId : ChartType?
  
  private var _chartArtist : String?
  
  public var _chartTitle : String?
  
  private var _chartNumber : Int?
  
  public var _position : Int?
  
  private var _subPosition : Int?
  
  private var _sides  : [SingleSide2] = []
  
  // MARK: Public Properties
  
  public var occChartEntryId : Int {
    _occChartEntryId!
  }
  
  public var chartId : ChartType {
    _chartId!
  }
  
  public var chartArtist : String {
    _chartArtist!
  }
  
  public var normalizedArtist : String {
    normalizeArtistName(name: chartArtist)
  }
  
  public var selectedNormalizedArtist : String = ""
  
  public var chartTitle : String {
    _chartTitle!
  }
  
  public var labelId : Int?
  
  public var catalogueNumber : String?
  
  public var chartNumber : Int {
    _chartNumber!
  }
  
  public var chartDate : Date {
    chartPublishDate2(chartType: chartId, chartNumber: chartNumber)!
  }
  
  public var position : Int {
    _position!
  }
  
  public var subPosition : Int {
    _subPosition!
  }
  
  public var lastPosition : Int?
  
  public var peakPosition : Int?
  
  public var weeksOnChart : Int?
  
  public var occArtistId : Int?
  
  public var occSongId : Int?
  
  // MARK: Private Methods
  
  private func decode(sqliteDataReader:SqliteDataReader?) -> Bool {
    
    guard let reader = sqliteDataReader else {
      return false
    }
    
    _occChartEntryId = reader.getInt(index: 0)!
    
    _chartId = ChartType(rawValue: reader.getInt(index: 1)!)
    
    _chartArtist = reader.getString(index: 2)!
    
    _chartTitle = reader.getString(index: 3)!
    
    labelId = reader.getInt(index: 4)
    
    catalogueNumber = reader.getString(index: 5)
    
    _chartNumber = reader.getInt(index: 6)!
    
    _position = reader.getInt(index: 7)!
    
    _subPosition = reader.getInt(index: 8)!
    
    lastPosition = reader.getInt(index: 9)
    
    peakPosition = reader.getInt(index: 10)
    
    weeksOnChart = reader.getInt(index: 11)
    
    occArtistId = reader.getInt(index: 12)
    
    occSongId = reader.getInt(index: 13)
    
    return true
    
  }
  
  // MARK: Public Methods
  
  public func save() {
    
    var sql = ""
    
    if _occChartEntryId == -1 {
      sql = "INSERT INTO [\(TABLE.OCC_CHART_ENTRY)] (" +
      "[\(OCC_CHART_ENTRY.OCC_CHART_ENTRY_ID)], " +
      "[\(OCC_CHART_ENTRY.CHART_ID)], " +
      "[\(OCC_CHART_ENTRY.CHART_ARTIST)], " +
      "[\(OCC_CHART_ENTRY.CHART_TITLE)], " +
      "[\(OCC_CHART_ENTRY.LABEL_ID)], " +
      "[\(OCC_CHART_ENTRY.CATALOGUE_NUMBER)], " +
      "[\(OCC_CHART_ENTRY.CHART_NUMBER)], " +
      "[\(OCC_CHART_ENTRY.POSITION)], " +
      "[\(OCC_CHART_ENTRY.SUB_POSITION)], " +
      "[\(OCC_CHART_ENTRY.LAST_POSITION)], " +
      "[\(OCC_CHART_ENTRY.PEAK_POSITION)], " +
      "[\(OCC_CHART_ENTRY.WEEKS_ON_CHART)], " +
      "[\(OCC_CHART_ENTRY.OCC_ARTIST_ID)], " +
      "[\(OCC_CHART_ENTRY.OCC_SONG_ID)]" +
      ") VALUES (" +
      "@\(OCC_CHART_ENTRY.OCC_CHART_ENTRY_ID), " +
      "@\(OCC_CHART_ENTRY.CHART_ID), " +
      "@\(OCC_CHART_ENTRY.CHART_ARTIST), " +
      "@\(OCC_CHART_ENTRY.CHART_TITLE), " +
      "@\(OCC_CHART_ENTRY.LABEL_ID), " +
      "@\(OCC_CHART_ENTRY.CATALOGUE_NUMBER), " +
      "@\(OCC_CHART_ENTRY.CHART_NUMBER), " +
      "@\(OCC_CHART_ENTRY.POSITION), " +
      "@\(OCC_CHART_ENTRY.SUB_POSITION), " +
      "@\(OCC_CHART_ENTRY.LAST_POSITION), " +
      "@\(OCC_CHART_ENTRY.PEAK_POSITION), " +
      "@\(OCC_CHART_ENTRY.WEEKS_ON_CHART), " +
      "@\(OCC_CHART_ENTRY.OCC_ARTIST_ID), " +
      "@\(OCC_CHART_ENTRY.OCC_SONG_ID)" +
      ")"
      _occChartEntryId = Database.nextCode(tableName: TABLE.OCC_CHART_ENTRY, primaryKey: OCC_CHART_ENTRY.OCC_CHART_ENTRY_ID)!
    }
    else {
      sql = "UPDATE [\(TABLE.OCC_CHART_ENTRY)] SET " +
      "[\(OCC_CHART_ENTRY.CHART_ID)] = @\(OCC_CHART_ENTRY.CHART_ID), " +
      "[\(OCC_CHART_ENTRY.CHART_ARTIST)] = @\(OCC_CHART_ENTRY.CHART_ARTIST), " +
      "[\(OCC_CHART_ENTRY.CHART_TITLE)] = @\(OCC_CHART_ENTRY.CHART_TITLE), " +
      "[\(OCC_CHART_ENTRY.LABEL_ID)] = @\(OCC_CHART_ENTRY.LABEL_ID), " +
      "[\(OCC_CHART_ENTRY.CATALOGUE_NUMBER)] = @\(OCC_CHART_ENTRY.CATALOGUE_NUMBER), " +
      "[\(OCC_CHART_ENTRY.CHART_NUMBER)] = @\(OCC_CHART_ENTRY.CHART_NUMBER), " +
      "[\(OCC_CHART_ENTRY.POSITION)] = @\(OCC_CHART_ENTRY.POSITION), " +
      "[\(OCC_CHART_ENTRY.SUB_POSITION)] = @\(OCC_CHART_ENTRY.SUB_POSITION), " +
      "[\(OCC_CHART_ENTRY.LAST_POSITION)] = @\(OCC_CHART_ENTRY.LAST_POSITION), " +
      "[\(OCC_CHART_ENTRY.PEAK_POSITION)] = @\(OCC_CHART_ENTRY.PEAK_POSITION), " +
      "[\(OCC_CHART_ENTRY.WEEKS_ON_CHART)] = @\(OCC_CHART_ENTRY.WEEKS_ON_CHART), " +
      "[\(OCC_CHART_ENTRY.OCC_ARTIST_ID)] = @\(OCC_CHART_ENTRY.OCC_ARTIST_ID), " +
      "[\(OCC_CHART_ENTRY.OCC_SONG_ID)] = @\(OCC_CHART_ENTRY.OCC_SONG_ID) " +
      "WHERE [\(OCC_CHART_ENTRY.OCC_CHART_ENTRY_ID)] = @\(OCC_CHART_ENTRY.OCC_CHART_ENTRY_ID)"
    }
    
    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
    
    if shouldClose {
      _ = conn.open()
    }
    
    let cmd = conn.createCommand()
    
    cmd.commandText = sql
    
    /*
     "CREATE TABLE [\(TABLE.OCC_CHART_ENTRY)] (" +
     "[\(OCC_CHART_ENTRY.OCC_CHART_ENTRY_ID)] INTEGER PRIMARY KEY," +
     "[\(OCC_CHART_ENTRY.CHART_ID)]           INT NOT NULL," +
     "[\(OCC_CHART_ENTRY.CHART_ARTIST)]       TEXT NOT NULL," +
     "[\(OCC_CHART_ENTRY.CHART_TITLE)]        TEXT NOT NULL," +
     "[\(OCC_CHART_ENTRY.LABEL_ID)]           INT," +
     "[\(OCC_CHART_ENTRY.CATALOGUE_NUMBER)]   TEXT," +
     "[\(OCC_CHART_ENTRY.CHART_NUMBER)]       INT NOT NULL," +
     "[\(OCC_CHART_ENTRY.POSITION)]           INT NOT NULL," +
     "[\(OCC_CHART_ENTRY.LAST_POSITION)]      TEXT NOT NULL," +
     "[\(OCC_CHART_ENTRY.PEAK_POSITION)]      INT NOT NULL," +
     "[\(OCC_CHART_ENTRY.WEEKS_ON_CHART)]     INT NOT NULL," +
     "[\(OCC_CHART_ENTRY.OCC_ARTIST_ID)]      INT," +
     "[\(OCC_CHART_ENTRY.OCC_SONG_ID)]        INT" +
     ")",
     */
    
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.OCC_CHART_ENTRY_ID)", value: occChartEntryId)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.CHART_ID)", value: chartId.rawValue)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.CHART_ARTIST)", value: chartArtist)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.CHART_TITLE)", value: chartTitle)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.LABEL_ID)", value: labelId)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.CATALOGUE_NUMBER)", value: catalogueNumber)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.CHART_NUMBER)", value: chartNumber)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.POSITION)", value: position)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.SUB_POSITION)", value: subPosition)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.LAST_POSITION)", value: lastPosition)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.PEAK_POSITION)", value: peakPosition)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.WEEKS_ON_CHART)", value: weeksOnChart)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.OCC_ARTIST_ID)", value: occArtistId)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.OCC_SONG_ID)", value: occSongId)
    
    _ = cmd.executeNonQuery()
    
    if shouldClose {
      conn.close()
    }
    
  }
  
  // MARK: Class Properties
  
  public static var columnNames : String {
    "[\(OCC_CHART_ENTRY.OCC_CHART_ENTRY_ID)], " +
    "[\(OCC_CHART_ENTRY.CHART_ID)], " +
    "[\(OCC_CHART_ENTRY.CHART_ARTIST)], " +
    "[\(OCC_CHART_ENTRY.CHART_TITLE)], " +
    "[\(OCC_CHART_ENTRY.LABEL_ID)], " +
    "[\(OCC_CHART_ENTRY.CATALOGUE_NUMBER)], " +
    "[\(OCC_CHART_ENTRY.CHART_NUMBER)], " +
    "[\(OCC_CHART_ENTRY.POSITION)], " +
    "[\(OCC_CHART_ENTRY.SUB_POSITION)], " +
    "[\(OCC_CHART_ENTRY.LAST_POSITION)], " +
    "[\(OCC_CHART_ENTRY.PEAK_POSITION)], " +
    "[\(OCC_CHART_ENTRY.WEEKS_ON_CHART)], " +
    "[\(OCC_CHART_ENTRY.OCC_ARTIST_ID)], " +
    "[\(OCC_CHART_ENTRY.OCC_SONG_ID)]"
  }
  
  public var index = 0
  
  public var sides : [SingleSide2] {
    
    if _sides.isEmpty {
      
      for bit in chartTitle.split(separator: "/") {
        _sides.append(SingleSide2(artist: chartArtist, title: String(bit)))
      }
      
    }
    
    return _sides
    
  }
  
  // MARK: Class Methods
  
  public static func getChartEntries(chartType:ChartType) -> [OCCChartEntry] {
    
    var result : [OCCChartEntry] = []
    
    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
    
    if shouldClose {
      _ = conn.open()
    }
    
    let cmd = conn.createCommand()
    
    cmd.commandText = "SELECT " + OCCChartEntry.columnNames + " FROM [\(TABLE.OCC_CHART_ENTRY)] " +
    "WHERE [\(OCC_CHART_ENTRY.CHART_ID)] = @\(OCC_CHART_ENTRY.CHART_ID) " +
    "ORDER BY [\(OCC_CHART_ENTRY.CHART_NUMBER)], [\(OCC_CHART_ENTRY.POSITION)], [\(OCC_CHART_ENTRY.SUB_POSITION)]"
    
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.CHART_ID)", value: chartType.rawValue)
    
    if let reader = cmd.executeReader() {
      
      while reader.read() {
        result.append(OCCChartEntry(reader: reader)!)
      }
      reader.close()
      
    }
    
    if shouldClose {
      conn.close()
    }
    
    return result
    
  }
  
  public static func delete(occChartEntryId:Int) {
    
    let sql = "DELETE FROM [\(TABLE.OCC_CHART_ENTRY)] " +
    "WHERE [\(OCC_CHART_ENTRY.OCC_CHART_ENTRY_ID)] = @\(OCC_CHART_ENTRY.OCC_CHART_ENTRY_ID)"
    
    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
    
    if shouldClose {
      _ = conn.open()
    }
    
    let cmd = conn.createCommand()
    
    cmd.commandText = sql
    
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.OCC_CHART_ENTRY_ID)", value: occChartEntryId)
    
    _ = cmd.executeNonQuery()
    
    if shouldClose {
      conn.close()
    }
    
  }
  
  public static func deleteChartWeek(chartType:ChartType, chartNumber:Int) {
    
    let sql = "DELETE FROM [\(TABLE.OCC_CHART_ENTRY)] " +
    "WHERE [\(OCC_CHART_ENTRY.CHART_NUMBER)] = @\(OCC_CHART_ENTRY.CHART_NUMBER) AND " +
    "[\(OCC_CHART_ENTRY.CHART_ID)] = @\(OCC_CHART_ENTRY.CHART_ID)"
    
    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
    
    if shouldClose {
      _ = conn.open()
    }
    
    let cmd = conn.createCommand()
    
    cmd.commandText = sql
    
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.CHART_NUMBER)", value: chartNumber)
    cmd.parameters.addWithValue(key: "@\(OCC_CHART_ENTRY.CHART_ID)", value: chartType.rawValue)
    
    _ = cmd.executeNonQuery()
    
    if shouldClose {
      conn.close()
    }
    
  }
  
}
