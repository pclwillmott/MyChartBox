//
//  UpdaterTools.swift
//  MyChartBox
//
//  Created by Paul Willmott on 13/12/2020.
//  Copyright © 2020 Paul Willmott. All rights reserved.
//

import Foundation

func getChart(chartId:Int, date:Date) {

  // Build web page url.
    
  var calendar = Calendar.current
  calendar.timeZone = TimeZone(secondsFromGMT: 0)!
  let year  = calendar.component(.year,  from: date)
  let month = calendar.component(.month, from: date)
  let day   = calendar.component(.day,   from: date)
  
  var fn = ""
  if chartId == 2 {
    fn = String(format:"https://www.officialcharts.com/charts/albums-chart/%04d%02d%02d/7502/", year, month, day)
  }
  else {
    fn = String(format:"https://www.officialcharts.com/charts/singles-chart/%04d%02d%02d/7501/", year, month, day)
  }

  // Retrieve page and decode.
    
  if let url = URL(string: fn) {
    do {
      let contents = try String(contentsOf: url)
      decodePage(chartId:chartId, input: contents, chartDate: date)
    }
    catch {
      print("contents could not be loaded")
    }
  }
  else {
    print("the URL was bad!")
  }
  
}

struct MyStat : Codable {
  let label : String
  let value : Int
  
}

struct MyChartRun : Codable {
  let description : String
  let highest : String
  let lowest : String
  let positions : [MyChartPosition]
}

struct MyDate : Codable {
  let rangeLabel : String
  let label : String
  let datetime : String
}

struct MyChartPosition : Codable {
  let position : String
  let date : MyDate
  let chart : String
}

struct MyInfo : Codable {
  
  let id : String
  let chart : String
  let url : String
  let peak : Int
  let thisWeek : Int
  let lastWeek : String
  let label : String
  let catNo : String
  let firstCharted : String
  let videoURL : String
  let purchaseLinks : [String:String]
  let stats : [MyStat]
  let chartRuns : [MyChartRun]
  let hideBuyButtons : Bool
  let colour : String
  let videoImage : String
  let videoImageSmall : String
  
  enum CodingKeys: CodingKey {
    case id
    case chart
    case url
    case peak
    case thisWeek
    case lastWeek
    case label
    case catNo
    case firstCharted
    case videoURL
    case purchaseLinks
    case stats
    case chartRuns
    case hideBuyButtons
    case colour
    case videoImage
    case videoImageSmall
  }

}


public func decode2024() {
 return
  
//  let path = "/Users/paul/Desktop/CHARTS/179719.json"
  let path = "https://backstage.officialcharts.com/ajax/charted-item/chart/448284/179719/"
  if let url = URL(string: path) {
    do {
      let data = try Data(contentsOf: url)
      let s = try JSONDecoder().decode(MyInfo.self, from: data)
      print("\(s)")
    }
    catch {
      print("contents could not be loaded")
    }
  }
  else {
    print("the URL was bad!")
  }

  let fn = "/Users/paul/Desktop/CHARTS/1.txt"
  
  if let url = URL(string: fn) {
    do {
   //   let contents = try String(contentsOf: url)
      let contents = try String(contentsOfFile: fn)
      let start = Date.timeIntervalSinceReferenceDate
      decodePage2024(input:contents)
      print(Date.timeIntervalSinceReferenceDate - start)
    }
    catch {
      print("contents could not be loaded")
    }
  }
  else {
    print("the URL was bad!")
  }
  

}


public class NewStyleChartEntry : NSObject {
  
  init(itemRef:String) {
    
    self.itemRef = itemRef
    
    super.init()
    
  }
  
  public var itemRef   : String
  public var infoRef   : String?
  public var playerRef : String?
  public var nid       : String?
  public var songTitle : String?
  public var songUrl   : String?
  public var artist    : String?
  public var artistUrl : String?
  public var lastWeek  : String?
  public var weeks     : String?
  
  public var position  : String {
    let split = itemRef.split(separator: "-")
    return String(UInt(split[2])! + 1)
  }
  
  public var peak      : String?
  public var infoUrl   : String?
  public var chartDate : Date?
  
  public var chartId   : String {
    let split = itemRef.split(separator: "-")
    return String(split[1])
  }
  
  public var label     : String?
  public var catalog   : String?
  
}

public func decodePage2024(input:String) {
  
  var entries : [String:NewStyleChartEntry] = [:]
  
  // data-title="FAIRYTALE OF NEW YORK"
  
  let startTags : [String] =
  [
    "data-item=\"",
    "data-info=\"",
    "data-player=\"",
    "data-title=\"",
    "data-artist=\"",
    "class=\"chart-artist text-lg inline-block\"><span>",
    "href=\"",
    "LW:",
    "Peak:",
    "Weeks",
  ]

  let endTags : [String] =
  [
    "\"",
    "\"",
    "\"",
    "\"",
    "\"",
    "</span>",
    "\"",
    "</span>",
    "</span>",
    "</span>",
  ]
  
  if #available(macOS 13.0, *) {
    
    
    /*
     {"element":738,
     "nid":1819,
     "title":1820,
     "url":1821,
     "artist":1822,
     "artistUrl":1823,
     "info":1824,
     "infoVisible":10,
     "lastWeek":1825,
     "new":10,
     "reentry":10,
     "imageSizeSmall":1826,
     "imageSizeLarge":1827,
     "imageSrcSmall":1828,
     "imageSrcLarge":1829,
     "bgColor":1830,
     "audioSrc":1831,
     "weeks":826,
     "peak":1653,
     "position":1638,
     "infoUrl":1832,
     "infoUrlType":709,
     "itemRef":1833,
     "infoRef":1834,
     "playerRef":1835}, // 25

     "445749",
     "OSCAR WINNING TEARS",
     "/songs/raye-oscar-winning-tears",
     "RAYE",
     "/artist/50464/raye",
     [],
     "53",
     [746,746],
     [748,748],
     "https://is1-ssl.mzstatic.com/image/thumb/Music112/v4/90/93/08/909308e3-94ca-dbf8-ebc7-0177bae4b9ad/197186999980.jpg/80x80bb.jpg",
     "https://is1-ssl.mzstatic.com/image/thumb/Music112/v4/90/93/08/909308e3-94ca-dbf8-ebc7-0177bae4b9ad/197186999980.jpg/247x247bb.jpg",
     "#f6f9fe",
     "https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview112/v4/97/b0/5f/97b05fbb-0a44-bea1-3b6f-3ab8fdb1cd59/mzaf_13711310438548603054.plus.aac.p.m4a",
     "https://backstage.officialcharts.com/ajax/charted-item/chart/448284/445749",
     "item-448284-61",
     "info-448284-61",
     "player-448284-61", // 18
     */
 
    var split = input.split(separator: "{\"element\":738,")

    for temp in split {
      
      if temp.prefix(6) == "\"nid\":" {
        
        var bits = temp.split(separator: "},")
        
        var bits2 : [String] = []
        
        var inField = false
        
        var part = ""
        
        for char in bits[1] {
        
          if inField && (char == "\"" || char == "]") {
            inField = false
          }
          else if !inField && (char == "\"" || char == "[") {
            inField = true
          }

          if !inField && char == "," {
            bits2.append(part)
            part = ""
          }
          else {
            part += "\(char)"
          }
        }
        
        if bits2[0] == "\"track-info\"" {
          bits2.removeFirst()
        }

        var index = bits2.count - 1
        
        var test = "\"item-"
        while index >= 0 && bits2[index].prefix(test.count) != test {
          index -= 1
        }
        
        if index >= 0 {
          
          var itemRef = bits2[index]
          itemRef.removeLast()
          itemRef.removeFirst()
          
          var item : NewStyleChartEntry?
          
          if var entry = entries[itemRef] {
            item = entry
          }
          else {
            item = NewStyleChartEntry(itemRef: itemRef)
          }
          
          index = bits2.count - 1
          
          test = "\"info-"
          while index >= 0 && bits2[index].prefix(test.count) != test {
            index -= 1
          }
          
          if index >= 0 {
            var infoRef = bits2[index]
            infoRef.removeLast()
            infoRef.removeFirst()
            item?.infoRef = infoRef
          }

          index = bits2.count - 1
          
          test = "\"player-"
          while index >= 0 && bits2[index].prefix(test.count) != test {
            index -= 1
          }
          
          if index >= 0 {
            var playerRef = bits2[index]
            playerRef.removeLast()
            playerRef.removeFirst()
            item?.playerRef = playerRef
          }

          index = bits2.count - 1
          test = "\"https://backstage.officialcharts.com/ajax/charted-item/chart/"
          while index >= 0 && bits2[index].prefix(test.count) != test {
            index -= 1
          }
          
          if index >= 0 {
            var infoUrl = bits2[index]
            infoUrl.removeFirst()
            infoUrl.removeLast()
            item?.infoUrl = infoUrl
          }
          
          index = bits2.count - 1
          test = "\"/artist/"
          while index >= 0 && bits2[index].prefix(test.count) != test {
            index -= 1
          }

          if index >= 0 {
            var artistUrl = bits2[index]
            artistUrl.removeFirst()
            artistUrl.removeLast()
            item?.artistUrl = artistUrl
          }

          index = bits2.count - 1
          test = "\"/songs/"
          while index >= 0 && bits2[index].prefix(test.count) != test {
            index -= 1
          }

          if index >= 0 {
            var songUrl = bits2[index]
            songUrl.removeFirst()
            songUrl.removeLast()
            item?.songUrl = songUrl
            index -= 1
            var songTitle = bits2[index]
            songTitle.removeFirst()
            songTitle.removeLast()
            item?.songTitle = songTitle
            index -= 1
            var nid = bits2[index]
            nid.removeFirst()
            nid.removeLast()
            item?.nid = nid
          }

          if let item {
            entries[item.itemRef] = item
          }
          
        }
        
      }
      
    }
    
    split = input.split(separator: "data-item=")
    
    for var contents in split {
      
      contents = "data-item=" + contents
      
      if contents.prefix(16) == "data-item=\"item-" {
        
        var start = ""
        var end = ""
        
        var item : NewStyleChartEntry?
        
        while !contents.isEmpty {
          
          var tagFound : Int?
          
          for tag in 0 ..< startTags.count {
            if contents.count >= startTags[tag].count {
              if contents.prefix(startTags[tag].count) == startTags[tag] {
                tagFound = tag
                start = startTags[tag]
                end = endTags[tag]
                break
              }
            }
          }
          
          // https://backstage.officialcharts.com/ajax/charted-item/chart/448284/447725
          
          if let tagFound {
            
            contents.removeFirst(start.count)
            
            var value = ""
            
            while contents.prefix(end.count) != end {
              value += String(contents.removeFirst())
            }
            
            contents.removeFirst(end.count)
            
            value = value.replacingOccurrences(of: "&amp;", with: "&")
            value = value.replacingOccurrences(of: "&#39;", with: "'")
            value = value.replacingOccurrences(of: "<wbr>", with: "")

            switch tagFound {
            case 0:
              if var entry = entries[value] {
                item = entry
              }
              else {
                item = NewStyleChartEntry(itemRef: value)
              }
              item?.itemRef = value
            case 1:
              item?.infoRef = value
            case 2:
              item?.playerRef = value
            case 3:
              item?.songTitle = value
            case 4:
              item?.artist = value
            case 6:
              if value.prefix(7) == "/songs/" {
                item?.songUrl = value
              }
              else if value.prefix(8) == "/artist/" {
                item?.artistUrl = value
              }
            case 5:
              item?.artist = value
            case 7,8,9:
              let split = value.split(separator: ">")
              switch tagFound {
              case 7:
                item?.lastWeek = String(split[1])
              case 8:
                item?.peak = String(split[1])
              case 9:
                item?.weeks = String(split[1])
              default:
                break
              }
            default:
              break
            }
            
            if tagFound == 9 {
              break
            }
            
          }
          else {
            contents.removeFirst()
          }
          
        }
        
        if let item {
          entries[item.itemRef] = item
          
          print("\(item.chartId) \(item.position): \(item.songTitle!) \(item.artist!)")
        }
        
      }
      
    }
  } else {
    // Fallback on earlier versions
  }
  /*
*/
}

func decodePage(chartId:Int, input:String, chartDate:Date) {
    
  let start_tags : [String] =
  [
    "<span class=\"position\">",
    "<span class=\"last-week",
    "<div class=\"title\">",
    "<div class=\"artist\">",
    "<div class=\"label-cat\"><span class=\"label\">",
    "<a href=\"\" data-productid=",
    "<!-- Peak Position-->",
    "<!-- Wks -->"
  ]
    
  let nl : Character = "\u{000d}\u{000a}"
    
  let lines : [Substring] = input.split(separator: nl)
  let n = lines.count
    
  var i : Int = 0
  var nextLine : Bool = false
  var activeTag : Int = 0;
    
  var position : String = ""
  var last_position : String = ""
  var title : String = ""
  var artist : String = ""
  var label : String = ""
  var number : (String,String) = ("","")
  var peak : String = ""
  var weeks : String = ""
    
  while i < n {
    let trimmedString = (lines[i]).trimmingCharacters(in: .whitespaces)
    if nextLine {
      switch (activeTag) {
      case 1:
        last_position = getValue(line: trimmedString)
      case 2:
        title = getValue(line: trimmedString)
      case 3:
        artist = getValue(line: trimmedString)
      case 6:
        peak = getValue(line: trimmedString)
      case 7:
        weeks = getValue(line: trimmedString)
      default:
        break
      }
      nextLine = false;
    }
    else {
      for tag_index in 0...start_tags.count-1 {
        let tag = start_tags[tag_index]
        if trimmedString.prefix(tag.count) == tag {
          switch (tag_index) {
          case 0:
            position = getValue(line: trimmedString)
          case 1:
            activeTag = tag_index
            nextLine = true
          case 2:
            activeTag = tag_index
            nextLine = true
          case 3:
            activeTag = tag_index
            nextLine = true
          case 4:
            label = getValue(line: trimmedString)
          case 5:
            number = getNumber(line: trimmedString)
            artist = String(artist.prefix(artist.count)).replacingOccurrences(of: "&amp;", with: "&")
            artist = String(artist.prefix(artist.count)).replacingOccurrences(of: "&#39;", with: "'")
            title = String(title.prefix(title.count)).replacingOccurrences(of: "&amp;", with: "&")
            title = String(title.prefix(title.count)).replacingOccurrences(of: "&#39;", with: "'")
            label = String(label.prefix(label.count)).replacingOccurrences(of: "&amp;", with: "&")
            label = String(label.prefix(label.count)).replacingOccurrences(of: "&#39;", with: "'")
            let chartObj = Chart(chartId: chartId)
            let artistObj = Artist(ukChartName: artist)
            let labelObj = Label(ukChartName: label)
            let chartListingObj = ChartListing(chartId: chartObj.chartId, artistId: artistObj.ArtistId, ukChartTitle: title, labelId: labelObj.LabelId, catalogueNumber: number.0, productType: number.1)
            let chartEntryObj = ChartEntry(chartListingId: chartListingObj.ChartListingId, chartDate: chartDate, position: position, lastPosition: last_position, highestPosition: peak, weeksOnChart: weeks)
            print("\(chartEntryObj.ChartEntryId) \"\(artistObj.ArtistName)\" \"\(chartListingObj.UKChartTitle)\" \"\(labelObj.UKChartName)\" \"\(chartListingObj.CatalogueNumber)\" \"\(chartEntryObj.ChartDate)\" \"\(chartEntryObj.Position)\"")
          case 6:
            activeTag = tag_index
            nextLine = true
          case 7:
            activeTag = tag_index
            nextLine = true
          default:
            break
          }
          break
        }
      }
    }
    i += 1
  }
    
}
  
func getValue(line:String) -> String {
  var result : String = ""
  var inTag : Bool = false;
  for c in line {
    if c == "<" {
      inTag = true;
    }
    else if c == ">" {
      inTag = false;
    }
    else if !inTag {
      result += String(c);
    }
  }
  return result
}

func getNumber(line:String) -> (String, String) {
  
  var result : String = ""
  var inTag : Bool = false;
  var index : Int = 0;
  
  for c in line {
    if inTag {
      if c == "\"" {
        inTag = false
        index += 1
        if index == 2 {
          break
        }
      }
      else {
        result += String(c)
      }
    }
    else if c == "\"" {
      inTag = true
    }
  }
  
  let parts = result.split(separator: "-")

  return (String(parts[2]), String(parts[3]))
}
