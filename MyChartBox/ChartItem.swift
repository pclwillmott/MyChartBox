// -----------------------------------------------------------------------------
// ChartItem.swift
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
//     13/12/2026  Paul Willmott - ChartItem.swift created
// -----------------------------------------------------------------------------

import Foundation

public class ChartItem {
  
  // MARK: Public Properties
  
  public var chartType : ChartType?
  
  public var chartDate : Date?
  
  public var position : Int?
  
  public var subPosition : Int?
  
  public var lastPosition : Int?
  
  public var peakPosition : Int?
  
  public var weeksOnChart : Int?
  
  public var artist : String?
  
  public var title : String?
  
  public var label : String?
  
  public var catalogueNumber : String?
  
  public var occArtistId : Int?
  
  public var occSongId : Int?

  public var chartNumber : Int? {
    
    guard let chartDate, let chartType else {
      return nil
    }
    
    return chartNumber2(chartType: chartType, date: chartDate)
    
  }
  
  // MARK: Public Class Methods
  
  // This function is for the old tables
  
  public static func getChartItems(chartType:ChartType) -> [ChartItem] {
    
    let conn = Database.getConnection()

    let shouldClose = conn.state != .Open
    
    if shouldClose {
      if conn.open() != .Open {
        return []
      }
    }
    
    var result : [ChartItem] = []
    
    let cmd = conn.createCommand()
     
    cmd.commandText =
    
    "SELECT T1.[\(CHART_ENTRY.CHART_DATE)], T1.[\(CHART_ENTRY.POSITION)], T1.[\(CHART_ENTRY.LAST_POSITION)], T1.[\(CHART_ENTRY.HIGHEST_POSITION)], T1.[\(CHART_ENTRY.WEEKS_ON_CHART)], T3.[\(CHART_LISTING.UKCHART_TITLE)], T5.[\(LABEL.UKCHART_NAME)], T3.[\(CHART_LISTING.CATALOGUE_NUMBER)], T4.[\(ARTIST.UKCHART_NAME)] FROM [\(TABLE.CHART_ENTRY)] AS T1 INNER JOIN [\(TABLE.CHART)] AS T2 ON T1.[\(CHART_ENTRY.CHART_ID)] = T2.[\(CHART.CHART_ID)] INNER JOIN [\(TABLE.CHART_LISTING)] AS T3 ON T1.[\(CHART_ENTRY.CHART_LISTING_ID)] = T3.[\(CHART_LISTING.CHART_LISTING_ID)] INNER JOIN [\(TABLE.ARTIST)] AS T4 ON T4.[\(ARTIST.ARTIST_ID)] = T3.[\(CHART_LISTING.ARTIST_ID)] INNER JOIN [\(TABLE.LABEL)] AS T5 ON T3.[\(CHART_LISTING.LABEL_ID)] = T5.[\(LABEL.LABEL_ID)] WHERE T1.[\(CHART_ENTRY.CHART_ID)] = @\(CHART_ENTRY.CHART_ID) ORDER BY T1.[\(CHART_ENTRY.CHART_DATE)], CAST(T1.[\(CHART_ENTRY.POSITION)] AS INT), T1.[\(CHART_ENTRY.CHART_ENTRY_ID)]"
    
    cmd.parameters.addWithValue(key: "@\(CHART_ENTRY.CHART_ID)", value: chartType.rawValue)

    if let reader = cmd.executeReader() {

      var lastPos = -1
      
      var subPos = 0
      
      while reader.read() {
        
        let item = ChartItem()
        
        item.chartType = chartType
        item.chartDate = reader.getDate(index: 0)
        item.position = Int(reader.getString(index: 1)!)
        
        if item.position != lastPos {
          subPos = 0
        }
        else {
          subPos += 1
        }
        
        item.subPosition = subPos
        
        lastPos = item.position!
        
        let pos = reader.getString(index: 2)!.uppercased().trimmingCharacters(in: .whitespaces)
        
        switch pos {
        case "NEW":
          item.lastPosition = -2
        case "RE", "-1":
          item.lastPosition = -1
        default:
          item.lastPosition = Int(pos)!
        }
        
        item.peakPosition = Int(reader.getString(index: 3)!)
        item.weeksOnChart = Int(reader.getString(index: 4)!)
        item.title = reader.getString(index: 5)
        item.label = reader.getString(index: 6)
        item.catalogueNumber = reader.getString(index: 7)
        item.artist = reader.getString(index: 8)
        
        result.append(item)
        
      }
      
      reader.close()
      
    }
    
    if shouldClose {
      conn.close()
    }
    
    return result

  }

}
