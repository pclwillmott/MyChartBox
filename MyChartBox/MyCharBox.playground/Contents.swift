import Cocoa

import Foundation
import iTunesLibrary

public enum ChartItemType {
  
  case chartType
  case dataArtist
  case dataTitle
  case label
  case catalogueNumber
  case productType
  case chartDate
  case position
  case lastPosition
  case highestPosition
  case weeksOnChart
  case artistIDNumber
  case artistIDName
  case songIDName
  case firstChartDate
  
}

public protocol ChartParserDelegate {
  func chartParseStarted()
  func chartParseCompleted()
  func chartParseAborted()
  func newChartEntry(position:Int)
  func chartItemFound(chartItemType:ChartItemType, item:String)
}

public class ParserDelegate : ChartParserDelegate {
  
  public func newChartEntry(position: Int) {
    print("Chart Position: \(position)")
  }
  
  public func chartItemFound(chartItemType: ChartItemType, item: String) {
    print("\(chartItemType) \"\(item)\"")
  }
  
  
  public func chartParseStarted() {
    print("Parse Started")
  }
  
  public func chartParseCompleted() {
    print("Parse Completed")
  }
  
  public func chartParseAborted() {
    print("Parse Aborted")
  }
  
}

public class ChartParser {
  
  // MARK: Constructors
  
  init(chartType:ChartType) {
    self.chartType = chartType
  }
  
  // MARK: Public Properties
  
  public var chartType : ChartType
  
  public var delegate : ChartParserDelegate?
  
  public func parse(path:String) {
    
    let cribs : [(chartItemType:ChartItemType, start:String, end:String)] = [
      (.songIDName, "href=\"https://www.officialcharts.com/songs/", "/\""),
      (.dataTitle, "data-title=\"", "\""),
      (.dataArtist, "data-artist=\"", "\""),
      (.lastPosition, "title=\"Last week\">LW: <span class=\"text-brand-pink font-bold\">", "</span>"),
      (.lastPosition, "title=\"Last week\">LW: <span class=\"text-brand-cobalt font-bold\">", "</span>"),
      (.highestPosition, "Peak: <span class=\"text-brand-cobalt font-bold\">", "</span>"),
      (.weeksOnChart, "Weeks: <span class=\"text-brand-pink font-bold\">", "</span>"),
      (.label, "<span>Label</span><span class=\"text-lg text-brand-cobalt\">", "</span>"),
      (.catalogueNumber, "<span>Catalogue number</span><span class=\"text-lg text-brand-cobalt\">", "</span>"),
      (.firstChartDate, "<span>First Chart Date</span><span class=\"text-lg text-brand-cobalt\"><time class=\"date\" pubdate=\"\" datetime=\"", "\">"),
      (.artistIDNumber, "href=\"https://www.officialcharts.com/artist/", "\"")
    ]
    
    var string = ""
    
    do {
      string = try String(contentsOfFile: path, encoding: String.Encoding.utf8)
    }
    catch {
      delegate?.chartParseAborted()
      return
    }
    
    delegate?.chartParseStarted()
    
    // data-item="item-
    
    let bits = string.split(separator: "data-item=\"item-")
    
    for position in 1 ..< bits.count {
      
      delegate?.newChartEntry(position: position)
      
      for crib in cribs {
        if let item = lookFor(start: crib.start, end: crib.end, index: position) {
          switch crib.chartItemType {
          case .artistIDNumber:
            let parts = item.split(separator: "/")
            delegate?.chartItemFound(chartItemType: .artistIDNumber, item: String(parts[0]))
            delegate?.chartItemFound(chartItemType: .artistIDName, item: String(parts[1]))
          default:
            delegate?.chartItemFound(chartItemType: crib.chartItemType, item: item)
          }
        }
      }
    }
    
    print(bits[1])
    // href="https://www.officialcharts.com/songs/lost-frequencies-are-you-with-me/"
    
    // data-title="SHUT UP &amp; DANCE"
    
    delegate?.chartParseCompleted()
    
    func lookFor(start:String, end:String, index:Int) -> String? {
      
      if let startIndex = bits[index].range(of: start)?.lowerBound {
        
        let dataStart = bits[index].index(startIndex, offsetBy: start.count)
        
        let subStr = String(bits[index][dataStart...bits[index].index(before: bits[index].endIndex)])
        
        if let endIndex = subStr.range(of: end)?.lowerBound {
          
          var result = String(subStr[subStr.startIndex..<endIndex])
          
          result = result.replacing("&amp;", with: "&")
          result = result.replacing("&#39;", with: "'")
          
          return result
          
        }
        
      }
      
      return nil

    }
    
  }
  
}

let parserDelegate = ParserDelegate()

let parser = ChartParser(chartType: .singles)
parser.delegate = parserDelegate
parser.parse(path: "/Users/paul/Desktop/CHARTS/Official Singles Chart on 30_7_1969 _ Official Charts.txt")
