// -----------------------------------------------------------------------------
// OCCArtist.swift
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
//     12/12/2026  Paul Willmott - OCCArtist.swift created
// -----------------------------------------------------------------------------

import Foundation

public class OCCArtist {
  
  // MARK: Constructors
  
  init?(reader:SqliteDataReader) {
    guard decode(sqliteDataReader: reader) else {
      return nil
    }
  }
  
  init?(occArtistId:Int) {
    
    var success = false
    
    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
     
    if shouldClose {
       _ = conn.open()
    }
     
    let cmd = conn.createCommand()
     
    cmd.commandText = "SELECT " + OCCArtist.columnNames + " FROM [\(TABLE.OCC_ARTIST)] " +
    "WHERE [\(OCC_ARTIST.OCC_ARTIST_ID)] = @\(OCC_ARTIST.OCC_ARTIST_ID)"

    cmd.parameters.addWithValue(key: "@\(OCC_ARTIST.OCC_ARTIST_ID)", value: occArtistId)
    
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
  
  init(occArtistName:String, chartId:ChartType) {
 
    self._occArtistId = -1
    self._chartId = chartId
    self._occArtistName = occArtistName

    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
     
    if shouldClose {
       _ = conn.open()
    }
     
    let cmd = conn.createCommand()
     
    cmd.commandText = "SELECT " + OCCArtist.columnNames + " FROM [\(TABLE.OCC_ARTIST)] " +
    "WHERE [\(OCC_ARTIST.CHART_ID)] = @\(OCC_ARTIST.CHART_ID) AND " +
          "[\(OCC_ARTIST.OCC_ARTIST_NAME)] = @\(OCC_ARTIST.OCC_ARTIST_NAME)"

    cmd.parameters.addWithValue(key: "@\(OCC_ARTIST.CHART_ID)", value: chartId.rawValue)
    cmd.parameters.addWithValue(key: "@\(OCC_ARTIST.OCC_ARTIST_NAME)", value: occArtistName)

    if let reader = cmd.executeReader() {
         
      _ = reader.read() && decode(sqliteDataReader: reader)
         
      reader.close()
         
    }
    
    if _occArtistId == -1 {
      save()
    }
       
    if shouldClose {
      conn.close()
    }

  }

  // MARK: Private Properties
  
  private var _occArtistId : Int?
  
  private var _occArtistName : String?
  
  private var _chartId : ChartType?

  // MARK: Public Properties
  
  public var occArtistId : Int {
    _occArtistId!
  }
  
  public var occArtistName : String {
    _occArtistName!
  }
  
  public var chartId : ChartType {
    _chartId!
  }

  // MARK: Private Methods
  
  private func decode(sqliteDataReader:SqliteDataReader?) -> Bool {
    
    guard let reader = sqliteDataReader else {
      return false
    }
    
    _occArtistId = reader.getInt(index: 0)!
    
    _chartId = ChartType(rawValue: reader.getInt(index: 1)!)
    
    _occArtistName = reader.getString(index: 2)!
    
    return true
    
  }
  
  private func save() {
    
    var sql = ""
    
    if _occArtistId == -1 {
      sql = "INSERT INTO [\(TABLE.OCC_ARTIST)] (" +
      "[\(OCC_ARTIST.OCC_ARTIST_ID)], " +
      "[\(OCC_ARTIST.CHART_ID)], " +
      "[\(OCC_ARTIST.OCC_ARTIST_NAME)]" +
      ") VALUES (" +
      "@\(OCC_ARTIST.OCC_ARTIST_ID), " +
      "@\(OCC_ARTIST.CHART_ID), " +
      "@\(OCC_ARTIST.OCC_ARTIST_NAME)" +
      ")"
      _occArtistId = Database.nextCode(tableName: TABLE.OCC_ARTIST, primaryKey: OCC_ARTIST.OCC_ARTIST_ID)!
    }
    else {
      sql = "UPDATE [\(TABLE.OCC_ARTIST)] SET " +
      "[\(OCC_ARTIST.CHART_ID)] = @\(OCC_ARTIST.CHART_ID), " +
      "[\(OCC_ARTIST.OCC_ARTIST_NAME)] = @\(OCC_ARTIST.OCC_ARTIST_NAME) " +
      "WHERE [\(OCC_ARTIST.OCC_ARTIST_ID)] = @\(OCC_ARTIST.OCC_ARTIST_ID)"
    }

    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
     
    if shouldClose {
       _ = conn.open()
    }
     
    let cmd = conn.createCommand()
     
    cmd.commandText = sql
    
    cmd.parameters.addWithValue(key: "@\(OCC_ARTIST.OCC_ARTIST_ID)", value: occArtistId)
    cmd.parameters.addWithValue(key: "@\(OCC_ARTIST.CHART_ID)", value: chartId.rawValue)
    cmd.parameters.addWithValue(key: "@\(OCC_ARTIST.OCC_ARTIST_NAME)", value: occArtistName)

    _ = cmd.executeNonQuery()

    if shouldClose {
      conn.close()
    }
    
  }

  // MARK: Class Properties
  
  public static var columnNames : String {
    "[\(OCC_ARTIST.OCC_ARTIST_ID)], " +
    "[\(OCC_ARTIST.CHART_ID)], " +
    "[\(OCC_ARTIST.OCC_ARTIST_NAME)]"
  }
  
}
