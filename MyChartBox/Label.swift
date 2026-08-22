//
//  Label.swift
//  MyChartBox
//
//  Created by Paul Willmott on 12/07/2020.
//  Copyright © 2020 Paul Willmott. All rights reserved.
//

import Foundation

public class Label : NSObject {

  // MARK: Constructors
  
  override init() {
    super.init()
  }
  
  init?(labelid:Int) {
    
    super.init()

    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
     
    if shouldClose {
       _ = conn.open()
    }
     
    let cmd = conn.createCommand()
     
    cmd.commandText = "SELECT " + Label.ColumnNames + " FROM [\(TABLE.LABEL)] " +
    "WHERE [\(LABEL.LABEL_ID)] = @\(LABEL.LABEL_ID)"
    
    cmd.parameters.addWithValue(key: "@\(LABEL.LABEL_ID)", value: labelid)

    if let reader = cmd.executeReader() {
         
      if reader.read() {
        decode(sqliteDataReader: reader)
      }
         
      reader.close()
         
    }
    
    if shouldClose {
      conn.close()
    }

    if labelId == -1 {
      return nil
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
     
    cmd.commandText = "SELECT " + Label.ColumnNames + " FROM [\(TABLE.LABEL)] " +
    "WHERE [\(LABEL.UKCHART_NAME)] = @\(LABEL.UKCHART_NAME)"
    
    cmd.parameters.addWithValue(key: "@\(LABEL.UKCHART_NAME)", value: ukChartName)

    if let reader = cmd.executeReader() {
         
      if reader.read() {
        decode(sqliteDataReader: reader)
      }
         
      reader.close()
         
    }
    
    if labelId == -1 {
      self.ukChartName = ukChartName
      save()
    }
       
    if shouldClose {
      conn.close()
    }

  }

  // MARK: Private Properties
  
  /*
  private var _labelId    : Int = -1
  private var _ukChartName : String = ""
  private var _modified    : Bool = false
  */

  // MARK: Public Properties
  
  public var labelId : Int = -1 {
    didSet {
      modified = true
    }
  }
  
  /*
  @objc dynamic public var labelId : Int {
    get {
      return _labelId
    }
    set(value) {
      if value != _labelId {
        willChangeValue(forKey: "labelId")
        _labelId = value
        didChangeValue(forKey: "labelId")
        modified = true
      }
    }
  }
  */
  
  public var ukChartName : String = "" {
    didSet {
      modified = true
    }
  }
  
  /*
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
  */
  
  public var modified : Bool = false
  
  /*
  @objc dynamic public var modified : Bool {
    get {
      return _modified
    }
    set(value) {
      if value != _modified {
        willChangeValue(forKey: "modified")
        _modified = value
        didChangeValue(forKey: "modified")
      }
    }
  }
  */
  
  // MARK: Private Methods
  
  private func decode(sqliteDataReader:SqliteDataReader?) {
    
    if let reader = sqliteDataReader {
      
      labelId = reader.getInt(index: 0)!
      
      if !reader.isDBNull(index: 1) {
        ukChartName = reader.getString(index: 1)!
      }

    }
    
    modified = false
    
  }


  // MARK: Public Methods
  
  public func save() {
    
    var sql = ""
    
    if labelId == -1 {
      sql = "INSERT INTO [\(TABLE.LABEL)] (" +
      "[\(LABEL.LABEL_ID)], " +
      "[\(LABEL.UKCHART_NAME)] " +
      ") VALUES (" +
      "@\(LABEL.LABEL_ID), " +
      "@\(LABEL.UKCHART_NAME) " +
      ")"
      labelId = Database.nextCode(tableName: TABLE.LABEL, primaryKey: LABEL.LABEL_ID)!
    }
    else {
      sql = "UPDATE [\(TABLE.LABEL)] SET " +
      "[\(LABEL.UKCHART_NAME)] = @\(LABEL.UKCHART_NAME) " +
      "WHERE [\(LABEL.LABEL_ID)] = @\(LABEL.LABEL_ID)"
    }

    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
     
    if shouldClose {
       _ = conn.open()
    }
     
    let cmd = conn.createCommand()
     
    cmd.commandText = sql
    
    cmd.parameters.addWithValue(key: "@\(LABEL.LABEL_ID)", value: labelId)
    cmd.parameters.addWithValue(key: "@\(LABEL.UKCHART_NAME)", value: ukChartName)
    
    _ = cmd.executeNonQuery()

    if shouldClose {
      conn.close()
    }
    
    modified = false

  }
  
  // MARK: Class Properties
  
  public static var ColumnNames : String {
    "[\(LABEL.LABEL_ID)], " +
    "[\(LABEL.UKCHART_NAME)] "
  }
  
}
