// -----------------------------------------------------------------------------
// GetChart.swift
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
//     27/08/2026  Paul Willmott - GetChart.swift created
// -----------------------------------------------------------------------------

import Foundation

public func getChart(chartType:ChartType, chartNumber:Int) -> [ChartEntry] {
  
  var result : [ChartEntry] = []
  
  guard let datePublished = chartPublishDate2(chartType: chartType, chartNumber: chartNumber) else {
    return result
  }
  
  let conn = Database.getConnection()
   
  let shouldClose = conn.state != .Open
    
  if shouldClose {
    _ = conn.open()
  }
    
  let cmd = conn.createCommand()
    
  cmd.commandText =
    "SELECT " + ChartEntry.columnNames + " " +
    "FROM [\(TABLE.CHART_ENTRY)] " +
    "WHERE [\(CHART_ENTRY.CHART_DATE)] = @\(CHART_ENTRY.CHART_DATE) AND " +
    "[\(CHART_ENTRY.CHART_ID)] = @\(CHART_ENTRY.CHART_ID) " +
    "ORDER BY CAST(\(CHART_ENTRY.POSITION) AS INTEGER)"

  cmd.parameters.addWithValue(key: "@\(CHART_ENTRY.CHART_DATE)", value: datePublished)
  cmd.parameters.addWithValue(key: "@\(CHART_ENTRY.CHART_ID)", value: chartType.rawValue)

  if let reader = cmd.executeReader() {
    
    while reader.read() {
      result.append(ChartEntry(reader: reader))
    }
    
    reader.close()
        
  }
   
  if shouldClose {
    conn.close()
  }
  
  return result

}

public func createMissingEntry(chartType:ChartType, chartDate:Date, position:Int) -> ChartEntry? {
  
  guard let chartNumber = chartNumber2(chartType: chartType, date: chartDate) else {
    return nil
  }
  
  let nextChart = getChart(chartType: chartType, chartNumber: chartNumber + 1)
  
  let test = "\(position)"
  
  for entry in nextChart {
    print("\(entry.lastPosition) \(entry.chartListing.artistObj.ukChartName)")
    if entry.lastPosition == test {
      print("\(entry.chartListing.artistObj.ukChartName)")
    }
  }
  return nil
  
}
