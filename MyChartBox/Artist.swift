//
//  Artist.swift
//  MyChartBox
//
//  Created by Paul Willmott on 11/07/2020.
//  Copyright © 2020 Paul Willmott. All rights reserved.
//

import Foundation

public class Artist : NSObject {
 
  // MARK: Constructors
  
  override init() {
    super.init()
  }
  
  init(reader:SqliteDataReader) {
    super.init()
    decode(sqliteDataReader: reader)
  }
  
  init(artistId:Int) {
    
    super.init()

    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
     
    if shouldClose {
       _ = conn.open()
    }
     
    let cmd = conn.createCommand()
     
    cmd.commandText = "SELECT " + Artist.ColumnNames + " FROM [\(TABLE.ARTIST)] " +
    "WHERE [\(ARTIST.ARTIST_ID)] = @\(ARTIST.ARTIST_ID)"

    cmd.parameters.addWithValue(key: "@\(ARTIST.ARTIST_ID)", value: artistId)
    
    if let reader = cmd.executeReader() {
         
      if reader.read() {
        decode(sqliteDataReader: reader)
      }
         
      reader.close()
         
    }
    
    if shouldClose {
      conn.close()
    }

  }

  init(ukChartName:String) {
    
    super.init()

    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
     
    if shouldClose {
       _ = conn.open()
    }
     
    let cmd = conn.createCommand()
     
    cmd.commandText = "SELECT " + Artist.ColumnNames + " FROM [\(TABLE.ARTIST)] " +
    "WHERE [\(ARTIST.UKCHART_NAME)] = @\(ARTIST.UKCHART_NAME)"

    cmd.parameters.addWithValue(key: "@\(ARTIST.UKCHART_NAME)", value: ukChartName)
    
    if let reader = cmd.executeReader() {
         
      if reader.read() {
        decode(sqliteDataReader: reader)
      }
         
      reader.close()
         
    }
    
    if artistId == -1 {
      self.ukChartName = ukChartName
      self.artistName = ukChartName
      self.sortName = ukChartName
      save()
    }
       
    if shouldClose {
      conn.close()
    }

  }

  // MARK: Private Properties

  /*
  private var _artistId    : Int = -1
  private var _ukChartName : String = ""
  private var _artistName  : String = ""
  private var _sortName    : String = ""
*/
  
  // MARK: Public Properties
  
  public var artistId = -1 {
    didSet {
      modified = true
    }
  }
  
  public var ukChartName = "" {
    didSet {
      modified = true
    }
  }
  
  public var artistName = "" {
    didSet {
      modified = true
    }
  }
  
  public var sortName = "" {
    didSet {
      modified = true
    }
  }
  
  public var idNumber : String? {
    didSet {
      modified = true
    }
  }
  
  public var idName : String? {
    didSet {
      modified = true
    }
  }

  public var modified : Bool = false
  
  /*
  @objc dynamic public var artistId : Int {
    get {
      return _artistId
    }
    set(value) {
      if value != _artistId {
        willChangeValue(forKey: "artistId")
        _artistId = value
        didChangeValue(forKey: "artistId")
        modified = true
      }
    }
  }
  
  @objc dynamic public var ukChartName : String {
    get {
      return _ukChartName
    }
    set(value) {
      if value != _ukChartName {
        willChangeValue(forKey: "ukChartName")
        _ukChartName = value
        didChangeValue(forKey: "ukChartName")
        modified = true
      }
    }
  }
  
  @objc dynamic public var artistName : String {
    get {
      return _artistName
    }
    set(value) {
      if value != _artistName {
        willChangeValue(forKey: "artistName")
        _artistName = value
        didChangeValue(forKey: "artistName")
        modified = true
      }
    }
  }
  */
  public var artistNameClean : String {
    get {
      let bits = artistName.replacingOccurrences(of: " FT ", with: " featuring ").capitalized.split(separator: "/")
      var temp = ""
      for i in 0...bits.count-1 {
        if i > 0 {
          if i == bits.count - 1 {
            temp += " and "
          }
          else {
            temp += ", "
          }
        }
        temp += bits[i]
      }

      return temp
    }
}
  
  /*
  @objc dynamic public var sortName : String {
    get {
      return _sortName
    }
    set(value) {
      if value != _sortName {
        willChangeValue(forKey: "sortName")
        _sortName = value
        didChangeValue(forKey: "sortName")
        modified = true
      }
    }
  }
  */
  
  // MARK: Private Methods
  
  private func decode(sqliteDataReader:SqliteDataReader?) {
    
    if let reader = sqliteDataReader {
      
      artistId = reader.getInt(index: 0)!
      
      if !reader.isDBNull(index: 1) {
        ukChartName = reader.getString(index: 1)!
      }
      
      if !reader.isDBNull(index: 2) {
        artistName = reader.getString(index: 2)!
      }
      
      if !reader.isDBNull(index: 3) {
        sortName = reader.getString(index: 3)!
      }

      if !reader.isDBNull(index: 4) {
        idNumber = reader.getString(index: 4)!
      }
      if !reader.isDBNull(index: 5) {
        idName = reader.getString(index: 5)!
      }

    }
    
    modified = false
    
  }

  
  // MARK: Public Methods
  
  public func save() {
    
    if modified {
      
      var sql = ""
      
      if artistId == -1 {
        sql = "INSERT INTO [\(TABLE.ARTIST)] (" +
        "[\(ARTIST.ARTIST_ID)], " +
        "[\(ARTIST.UKCHART_NAME)], " +
        "[\(ARTIST.ARTIST_NAME)], " +
        "[\(ARTIST.SORT_NAME)], " +
        "[\(ARTIST.ID_NUMBER)], " +
        "[\(ARTIST.ID_NAME)]" +
        ") VALUES (" +
        "@\(ARTIST.ARTIST_ID), " +
        "@\(ARTIST.UKCHART_NAME), " +
        "@\(ARTIST.ARTIST_NAME), " +
        "@\(ARTIST.SORT_NAME), " +
        "@\(ARTIST.ID_NUMBER), " +
        "@\(ARTIST.ID_NAME)" +
        ")"
        artistId = Database.nextCode(tableName: TABLE.ARTIST, primaryKey: ARTIST.ARTIST_ID)!
      }
      else {
        sql = "UPDATE [\(TABLE.ARTIST)] SET " +
        "[\(ARTIST.UKCHART_NAME)] = @\(ARTIST.UKCHART_NAME), " +
        "[\(ARTIST.ARTIST_NAME)] = @\(ARTIST.ARTIST_NAME), " +
        "[\(ARTIST.SORT_NAME)] = @\(ARTIST.SORT_NAME), " +
        "[\(ARTIST.ID_NUMBER)] = @\(ARTIST.ID_NUMBER), " +
        "[\(ARTIST.ID_NAME)] = @\(ARTIST.ID_NAME) " +
        "WHERE [\(ARTIST.ARTIST_ID)] = @\(ARTIST.ARTIST_ID)"
      }

      let conn = Database.getConnection()
      
      let shouldClose = conn.state != .Open
       
      if shouldClose {
         _ = conn.open()
      }
       
      let cmd = conn.createCommand()
       
      cmd.commandText = sql
      
      cmd.parameters.addWithValue(key: "@\(ARTIST.ARTIST_ID)", value: artistId)
      cmd.parameters.addWithValue(key: "@\(ARTIST.UKCHART_NAME)", value: ukChartName)
      cmd.parameters.addWithValue(key: "@\(ARTIST.ARTIST_NAME)", value: artistName)
      cmd.parameters.addWithValue(key: "@\(ARTIST.SORT_NAME)", value: sortName)
      cmd.parameters.addWithValue(key: "@\(ARTIST.ID_NUMBER)", value: idNumber)
      cmd.parameters.addWithValue(key: "@\(ARTIST.ID_NAME)", value: idNumber)

      _ = cmd.executeNonQuery()

      if shouldClose {
        conn.close()
      }
      
      modified = false
      
    }

  }
  
  // MARK: Class Properties
  
  public static var ColumnNames : String {
    "[\(ARTIST.ARTIST_ID)], " +
    "[\(ARTIST.UKCHART_NAME)], " +
    "[\(ARTIST.ARTIST_NAME)], " +
    "[\(ARTIST.SORT_NAME)], " +
    "[\(ARTIST.ID_NUMBER)], " +
    "[\(ARTIST.ID_NAME)]"
  }
  
}
