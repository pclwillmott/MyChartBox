//
//  ChartListing.swift
//  MyChartBox
//
//  Created by Paul Willmott on 12/07/2020.
//  Copyright © 2020 Paul Willmott. All rights reserved.
//

import Foundation

public class ChartListing : NSObject {
  
  // MARK: Constructors
  
  init?(sqliteDataReader:SqliteDataReader?) {
    super.init()
    guard let sqliteDataReader else {
      return nil
    }
    decode(sqliteDataReader:sqliteDataReader)
  }
  
  init(listingId:Int) {
    
    super.init()
    
    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
    
    if shouldClose {
      _ = conn.open()
    }
    
    let cmd = conn.createCommand()
    
    cmd.commandText = "SELECT " + ChartListing.columnNames + " FROM [\(TABLE.CHART_LISTING)] " +
    "WHERE [\(CHART_LISTING.CHART_LISTING_ID)] = @\(CHART_LISTING.CHART_LISTING_ID)"
    
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.CHART_LISTING_ID)", value: listingId)
    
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
  
  init(
    chartType:ChartType,
    artistId:Int,
    ukChartTitle:String,
    labelId:Int,
    catalogueNumber:String,
    productType:String,
    songIDName:String?,
    firstChartDate:Date?
  ) {
    
    self.chartType = chartType
    self.artistId = artistId
    self.ukChartTitle = ukChartTitle
    self.labelId = labelId
    self.catalogueNumber = catalogueNumber
    self.productType = productType
    self.songIDName = songIDName
    self.firstChartDate = firstChartDate
    
    super.init()
    
    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
    
    if shouldClose {
      _ = conn.open()
    }
    
    let cmd = conn.createCommand()
    
    cmd.commandText = "SELECT " + ChartListing.columnNames + " FROM [\(TABLE.CHART_LISTING)] " +
    "WHERE [\(CHART_LISTING.CHART_ID)] = @\(CHART_LISTING.CHART_ID) AND " +
    "[\(CHART_LISTING.ARTIST_ID)] = @\(CHART_LISTING.ARTIST_ID) AND " +
    "[\(CHART_LISTING.UKCHART_TITLE)] = @\(CHART_LISTING.UKCHART_TITLE) AND " +
    "[\(CHART_LISTING.LABEL_ID)] = @\(CHART_LISTING.LABEL_ID) AND " +
    "[\(CHART_LISTING.CATALOGUE_NUMBER)] = @\(CHART_LISTING.CATALOGUE_NUMBER) AND " +
    "[\(CHART_LISTING.PRODUCT_TYPE)] = @\(CHART_LISTING.PRODUCT_TYPE)"
    
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.CHART_ID)", value: chartType.rawValue)
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.ARTIST_ID)", value: artistId)
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.UKCHART_TITLE)", value: ukChartTitle)
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.LABEL_ID)", value: labelId)
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.CATALOGUE_NUMBER)", value: catalogueNumber)
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.PRODUCT_TYPE)", value: productType)
    
    if let reader = cmd.executeReader() {
      
      if reader.read() {
        decode(sqliteDataReader: reader)
      }
      
      reader.close()
      
    }
    
    if chartListingId == -1 {
      save()
    }
    
    if shouldClose {
      conn.close()
    }
    
  }
  
  // MARK: Private Properties
  
  /*
  private var _chartListingId  : Int = -1
  private var _chartType       : ChartType = .singles
  private var _artistId        : Int = -1
  private var _ukChartTitle    : String = ""
  private var _labelId         : Int = -1
  private var _catalogueNumber : String = ""
  private var _productType     : String = ""
   */
  private var _artist : Artist?
  private var _label  : Label?
  private var _sides  : [SingleSide] = []
  
  var _musicAlbums : [MusicAlbum] = []
  
  // MARK: Public Properties
  
  public var chartListingId : Int = -1 {
    didSet {
      modified = true
    }
  }
  /*
  public var chartListingId : Int {
    get {
      return _chartListingId
    }
    set(value) {
      if value != _chartListingId {
        _chartListingId = value
        modified = true
      }
    }
  }
  */
  
  public var chartType : ChartType = .singles {
    didSet {
      modified = true
    }
  }
  
  /*
  public var chartType : ChartType {
    get {
      return _chartType
    }
    set(value) {
      if value != _chartType {
        _chartType = value
        modified = true
      }
    }
  }
  */
  
  public var artistId : Int = -1 {
    didSet {
      modified = true
    }
  }
  
  /*
  public var artistId : Int {
    get {
      return _artistId
    }
    set(value) {
      if value != _artistId {
        _artistId = value
        modified = true
      }
    }
  }
   */
  
  public var artistObj : Artist {
    
    if let _artist {
      return _artist
    }
    
    _artist = Artist(artistId: artistId)
    
    return _artist!
    
  }
  
  public var ukChartTitle : String = "" {
    didSet {
      modified = true
    }
  }
  
  /*
  public var ukChartTitle : String {
    get {
      return _ukChartTitle
    }
    set(value) {
      if value != _ukChartTitle {
        _ukChartTitle = value
        modified = true
      }
    }
  }
 */
  
  public var labelId : Int = -1 {
    didSet {
      modified = true
    }
  }
  
  /*
  public var labelId : Int {
    get {
      return _labelId
    }
    set(value) {
      if value != _labelId {
        _labelId = value
        modified = true
      }
    }
  }
  */
  
  public var labelObj : Label? {
    
    if let _label {
      return _label
    }
    
    _label = Label(labelid:labelId)
    
    return _label
    
  }
  
  public var catalogueNumber : String = "" {
    didSet {
      modified = true
    }
  }
  /*
  public var catalogueNumber : String {
    get {
      return _catalogueNumber
    }
    set(value) {
      if value != _catalogueNumber {
        _catalogueNumber = value
        modified = true
      }
    }
  }
  */
  
  public var productType : String = "" {
    didSet {
      modified = true
    }
  }
  
  /*
  public var productType : String {
    get {
      return _productType
    }
    set(value) {
      if value != _productType {
        _productType = value
        modified = true
      }
    }
  }
  */
  
  public var songIDName : String? {
    didSet {
      modified = true
    }
  }
  
  public var firstChartDate : Date? {
    didSet {
      modified = true
    }
  }
  
  public var modified : Bool = false
  
  var ukChartTitleClean : String {
 
    let singleSides = sides
      
    var temp = ""
    
    switch (singleSides.count) {
    case 2:
      temp = "the double A side "
    case 3:
      temp = "the triple A side "
    case 4:
      temp = "the quadruple A side "
    default:
      break
    }

    for i in 0...singleSides.count - 1 {
      if i > 0 {
        if i == singleSides.count - 1 {
          temp += " and "
        }
        else {
          temp += ", "
        }
      }
      temp += singleSides[i].ukChartTitleClean
    }
    
    return temp

  }
  
  public var sides : [SingleSide] {
    if _sides.count == 0 {
      let bits = ukChartTitle.split(separator: "/")
      for bit in bits {
        let side = SingleSide()
        side.ukChartTitle = String(bit)
        side.artistId = artistId
        _sides.append(side)
      }
    }
    return _sides
  }
  
  public var musicAlbums : [MusicAlbum] {
      
    if _musicAlbums.count == 0 {
      
      let matches = musicLibrary.find(artistName: artistObj.ukChartName, albumName: ukChartTitle)
      
      for album in matches {
        _musicAlbums.append(album)
      }
      
    }
    
    return _musicAlbums
    
  }
  
  // MARK: Private Methods
  
  private func decode(sqliteDataReader:SqliteDataReader?) {
    
    if let reader = sqliteDataReader {
      
      chartListingId = reader.getInt(index: 0)!
      
      if !reader.isDBNull(index: 1) {
        chartType = ChartType(rawValue: reader.getInt(index: 1)!)!
      }
      
      if !reader.isDBNull(index: 2) {
        artistId = reader.getInt(index: 2)!
      }
      
      if !reader.isDBNull(index: 3) {
        ukChartTitle = reader.getString(index: 3)!
      }
      
      if !reader.isDBNull(index: 4) {
        labelId = reader.getInt(index: 4)!
      }
      
      if !reader.isDBNull(index: 5) {
        catalogueNumber = reader.getString(index: 5)!
      }
      
      if !reader.isDBNull(index: 6) {
        productType = reader.getString(index: 6)!
      }

      if !reader.isDBNull(index: 7) {
        songIDName = reader.getString(index: 7)!
      }

      if !reader.isDBNull(index: 8) {
        firstChartDate = reader.getDate(index: 8)!
      }

    }
    
    modified = false
    
  }
  
  // MARK: Public Methods
  
  public func save() {
    
    var sql = ""
    
    if chartListingId == -1 {
      sql = "INSERT INTO [\(TABLE.CHART_LISTING)] (" +
      "[\(CHART_LISTING.CHART_LISTING_ID)], " +
      "[\(CHART_LISTING.CHART_ID)], " +
      "[\(CHART_LISTING.ARTIST_ID)], " +
      "[\(CHART_LISTING.UKCHART_TITLE)], " +
      "[\(CHART_LISTING.LABEL_ID)], " +
      "[\(CHART_LISTING.CATALOGUE_NUMBER)], " +
      "[\(CHART_LISTING.PRODUCT_TYPE)], " +
      "[\(CHART_LISTING.SONG_ID_NAME)], " +
      "[\(CHART_LISTING.FIRST_CHART_DATE)]" +
      ") VALUES (" +
      "@\(CHART_LISTING.CHART_LISTING_ID), " +
      "@\(CHART_LISTING.CHART_ID), " +
      "@\(CHART_LISTING.ARTIST_ID), " +
      "@\(CHART_LISTING.UKCHART_TITLE), " +
      "@\(CHART_LISTING.LABEL_ID), " +
      "@\(CHART_LISTING.CATALOGUE_NUMBER), " +
      "@\(CHART_LISTING.PRODUCT_TYPE), " +
      "@\(CHART_LISTING.SONG_ID_NAME), " +
      "@\(CHART_LISTING.FIRST_CHART_DATE)" +
      ")"
      chartListingId = Database.nextCode(tableName: TABLE.CHART_LISTING, primaryKey: CHART_LISTING.CHART_LISTING_ID)!
    }
    else {
      sql = "UPDATE [\(TABLE.CHART_LISTING)] SET " +
      "[\(CHART_LISTING.CHART_ID)] = @\(CHART_LISTING.CHART_ID), " +
      "[\(CHART_LISTING.ARTIST_ID)] = @\(CHART_LISTING.ARTIST_ID), " +
      "[\(CHART_LISTING.UKCHART_TITLE)] = @\(CHART_LISTING.UKCHART_TITLE), " +
      "[\(CHART_LISTING.LABEL_ID)] = @\(CHART_LISTING.LABEL_ID), " +
      "[\(CHART_LISTING.CATALOGUE_NUMBER)] = @\(CHART_LISTING.CATALOGUE_NUMBER), " +
      "[\(CHART_LISTING.PRODUCT_TYPE)] = @\(CHART_LISTING.PRODUCT_TYPE), " +
      "[\(CHART_LISTING.SONG_ID_NAME)] = @\(CHART_LISTING.SONG_ID_NAME), " +
      "[\(CHART_LISTING.FIRST_CHART_DATE)] = @\(CHART_LISTING.FIRST_CHART_DATE) " +
      "WHERE [\(CHART_LISTING.CHART_LISTING_ID)] = @\(CHART_LISTING.CHART_LISTING_ID)"
    }
    
    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
    
    if shouldClose {
      _ = conn.open()
    }
    
    let cmd = conn.createCommand()
    
    cmd.commandText = sql
    
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.CHART_LISTING_ID)", value: chartListingId)
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.CHART_ID)", value: chartType.rawValue)
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.ARTIST_ID)", value: artistId)
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.UKCHART_TITLE)", value: ukChartTitle)
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.LABEL_ID)", value: labelId)
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.CATALOGUE_NUMBER)", value: catalogueNumber)
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.PRODUCT_TYPE)", value: productType)
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.SONG_ID_NAME)", value: songIDName)
    cmd.parameters.addWithValue(key: "@\(CHART_LISTING.FIRST_CHART_DATE)", value: firstChartDate)

    _ = cmd.executeNonQuery()
    
    if shouldClose {
      conn.close()
    }
    
    modified = false

  }
  
  public func bestAlbum() -> MusicAlbum? {
    
    var _bestAlbum : MusicAlbum?
    
    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
    
    if shouldClose {
      _ = conn.open()
    }
    
    let cmd = conn.createCommand()
    
    cmd.commandText =
    "SELECT [\(TRACK_OVERRIDE.MUSIC_PID)], [\(TRACK_OVERRIDE.NOT_THIS_TRACK)]  FROM [\(TABLE.TRACK_OVERRIDE)] " +
    "WHERE [\(TRACK_OVERRIDE.CHART_LISTING_ID)] = @\(TRACK_OVERRIDE.CHART_LISTING_ID) AND " +
    "[\(TRACK_OVERRIDE.SIDE_INDEX)] = 1"
    
    cmd.parameters.addWithValue(key: "@\(TRACK_OVERRIDE.CHART_LISTING_ID)", value: chartListingId)
    
    var notThisAlbum = 0
    
    if let reader = cmd.executeReader() {
      
      if reader.read() {
        
        if reader.isDBNull(index: 0) {
          print("ChartListing.bestAlbum: override without musicPid")
        }
        else {
          
          let musicPid = reader.getInt(index: 0)!
          
          if !reader.isDBNull(index: 1) {
            notThisAlbum = reader.getInt(index: 1)!
          }
          
          if notThisAlbum == 0 {
            
            if let musicAlbum = musicLibrary.albums[musicPid] {
              
              let fm = FileManager.default
              
              var albumOK = true
              
              for musicTrack in musicAlbum.iTunesTracksSorted {
                if !fm.fileExists(atPath: musicTrack.location) {
                  albumOK = false
                  print(musicTrack.location)
                }
              }
              
              if albumOK {
                _bestAlbum = musicAlbum
              }
            }
            
          }
          
        }
        
      }
      
      reader.close()
      
    }
    
    if shouldClose {
      conn.close()
    }
    
    if notThisAlbum == 0 && _bestAlbum == nil {
      for album in musicAlbums {
        _bestAlbum = album
        break
      }
    }
    
    return _bestAlbum
  }
  
  public func bestTrack(index:Int) -> MusicTrack? {
    
    var _bestTrack : MusicTrack?
    
    let conn = Database.getConnection()
    
    let shouldClose = conn.state != .Open
    
    if shouldClose {
      _ = conn.open()
    }
    
    let cmd = conn.createCommand()
    
    cmd.commandText =
    "SELECT [\(TRACK_OVERRIDE.MUSIC_PID)], [\(TRACK_OVERRIDE.NOT_THIS_TRACK)]  FROM [\(TABLE.TRACK_OVERRIDE)] " +
    "WHERE [\(TRACK_OVERRIDE.CHART_LISTING_ID)] = @\(TRACK_OVERRIDE.CHART_LISTING_ID) AND " +
    "[\(TRACK_OVERRIDE.SIDE_INDEX)] = @\(TRACK_OVERRIDE.SIDE_INDEX)"
    
    cmd.parameters.addWithValue(key: "@\(TRACK_OVERRIDE.CHART_LISTING_ID)", value: chartListingId)
    cmd.parameters.addWithValue(key: "@\(TRACK_OVERRIDE.SIDE_INDEX)", value: index)
    
    var notThisTrack = 0
    
    if let reader = cmd.executeReader() {
      
      if reader.read() {
        
        if reader.isDBNull(index: 0) {
          print("ChartListing.bestTrack: override without musicPid")
        }
        else {
          
          let musicPid = reader.getInt(index: 0)!
          
          if !reader.isDBNull(index: 1) {
            notThisTrack = reader.getInt(index: 1)!
          }
          
          if notThisTrack == 0 {
            
            if let musicTrack = musicLibrary.tracks[musicPid] {
              
              let fm = FileManager.default
              
              if fm.fileExists(atPath: musicTrack.location) {
                _bestTrack = musicTrack
              }
              else {
                print(musicTrack.location)
              }
              
            }
            
          }
          
        }
        
      }
      
      reader.close()
      
    }
    
    if shouldClose {
      conn.close()
    }
    
    if notThisTrack == 0 && _bestTrack == nil {
      let side = sides[index]
      for itrack in side.musicTracks {
        _bestTrack = itrack
        break
      }
    }
    
    return _bestTrack
  }
  
  // MARK: Class Properties
  
  public static var columnNames : String {
    "[\(CHART_LISTING.CHART_LISTING_ID)], " +
    "[\(CHART_LISTING.CHART_ID)], " +
    "[\(CHART_LISTING.ARTIST_ID)], " +
    "[\(CHART_LISTING.UKCHART_TITLE)], " +
    "[\(CHART_LISTING.LABEL_ID)], " +
    "[\(CHART_LISTING.CATALOGUE_NUMBER)], " +
    "[\(CHART_LISTING.PRODUCT_TYPE)], " +
    "[\(CHART_LISTING.SONG_ID_NAME)], " +
    "[\(CHART_LISTING.FIRST_CHART_DATE)]"
  }
    
}

