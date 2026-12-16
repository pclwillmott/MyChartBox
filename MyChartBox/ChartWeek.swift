// -----------------------------------------------------------------------------
// ChartWeek.swift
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
//     13/12/2026  Paul Willmott - ChartWeek.swift created
// -----------------------------------------------------------------------------

import Foundation

public class ChartWeek {
  
  // MARK: Public Properties
  
  public var chartItems : [OCCChartEntry] = []
  
  public var chartDate : Date? {
    
    guard !chartItems.isEmpty else {
      return nil
    }
    
    return chartItems[0].chartDate
    
  }

  public var chartNumber : Int? {
    
    guard !chartItems.isEmpty else {
      return nil
    }
    
    return chartItems[0].chartNumber
    
  }
  
  public func findAllMatches(position: Int) -> [OCCChartEntry] {
      // Helper to find either the leftmost (first) or rightmost (last) index
      func findBound(isFirst: Bool) -> Int? {
          var low = 0
          var high = chartItems.count - 1
          var boundIndex: Int? = nil

          while low <= high {
              let mid = low + (high - low) / 2
            let midValue = chartItems[mid].position

              if midValue == position {
                  boundIndex = mid
                  if isFirst {
                      high = mid - 1 // Keep searching left for earlier duplicates
                  } else {
                      low = mid + 1  // Keep searching right for later duplicates
                  }
              } else if midValue < position {
                  low = mid + 1
              } else {
                  high = mid - 1
              }
          }
          return boundIndex
      }

      // 1. Find the start index; if nil, the target doesn't exist at all
      guard let firstIndex = findBound(isFirst: true),
            let lastIndex = findBound(isFirst: false) else {
          return []
      }

      // 2. Return the exact slice containing all duplicates
      return Array(chartItems[firstIndex...lastIndex])
    
  }

}
