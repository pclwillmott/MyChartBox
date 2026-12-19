// -----------------------------------------------------------------------------
// ReadFile.swift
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
//     19/12/2026  Paul Willmott - ReadFile.swift created
// -----------------------------------------------------------------------------

import Foundation
import AppKit

public func readFile(path:String, showAlert:Bool = false) {
  
  let parserDelegate = ParserDelegate()

  let parser = ChartParser()
  parser.delegate = parserDelegate
  parser.parse(path: path)

  if parserDelegate.allOK {
    
    var subcode = 0
    var lastPosition = -1
    
    for entry in parserDelegate.chart {
      
      // Update Old Style Tables
      
      let chart = Chart(chartType: entry.chartType!)
      
      let label = Label(ukChartName: entry.label!)
      
      if false {
        
        let artist = Artist(ukChartName: entry.dataArtist!, idNumber: entry.artistIDNumber, idName: entry.artistIDName)
        
        artist.save()
        
        let chartListing = ChartListing(chartType: chart.chartType, artistId: artist.artistId, ukChartTitle: entry.dataTitle!, labelId: label.labelId, catalogueNumber: entry.catalogueNumber, productType: "SINGLE", songIDName: entry.songIDName, firstChartDate: entry.firstChartDate)
        
        chartListing.save()
        
        let chartEntry = ChartEntry(chartListingId: chartListing.chartListingId, chartDate: entry.chartDate!, position: "\(entry.position!)", lastPosition: entry.lastPosition ?? "New", highestPosition: entry.highestPosition!, weeksOnChart: entry.weeksOnChart!)
        
        chartEntry.save()
        
      }
      
      // Update New Style Tables
      
      let newArtist = OCCArtist(occArtistName: entry.artistIDName!, chartId: entry.chartType!)
      
      let newSong = OCCSong(chartId: entry.chartType!, occSongName: entry.songIDName!, occArtistId: newArtist.occArtistId)
      
      if lastPosition != entry.position! {
        subcode = 0
      }
      
      let occChartEntry = OCCChartEntry(chartId: entry.chartType!, chartArtist: entry.dataArtist!, chartTitle: entry.dataTitle!, chartNumber: entry.chartNumber!, position: entry.position!, subPosition: subcode)
      
      if occChartEntry.catalogueNumber == nil {
        occChartEntry.catalogueNumber = entry.catalogueNumber
      }
      
      if occChartEntry.labelId == nil {
        occChartEntry.labelId = label.labelId
      }
      
      if occChartEntry.occArtistId == nil {
        occChartEntry.occArtistId = newArtist.occArtistId
      }
      
      if occChartEntry.occSongId == nil {
        occChartEntry.occSongId = newSong.occSongId
      }
      
      if occChartEntry.lastPosition == nil {
        
        switch entry.lastPosition!.lowercased().trimmingCharacters(in: .whitespaces) {
        case "new":
          occChartEntry.lastPosition = -2
        case "re", "-1":
          occChartEntry.lastPosition = -1
        default:
          occChartEntry.lastPosition = Int(entry.lastPosition!)
        }
        
      }
      
      if occChartEntry.peakPosition == nil {
        occChartEntry.peakPosition = Int(entry.highestPosition!)
      }
      
      if occChartEntry.weeksOnChart == nil {
        occChartEntry.weeksOnChart = Int(entry.weeksOnChart!)
      }
      
      occChartEntry.save()
      
      lastPosition = entry.position!
      
      subcode += 1
      
    }
    
    clearCounts(chartType: parserDelegate.chart[0].chartType!)
    
    if showAlert {
      
      let alert = NSAlert()
      
      alert.messageText = "Load Completed"
      alert.informativeText = parserDelegate.alertMessage
      alert.addButton(withTitle: String(localized: "OK"))
      alert.alertStyle = .informational
      
      alert.runModal()
      
    }
    else {
      
      let alert = NSAlert()
      
      alert.messageText = "Load Failed"
      alert.informativeText = parserDelegate.alertMessage
      alert.addButton(withTitle: String(localized: "OK"))
      alert.alertStyle = .critical
      
      alert.runModal()
      
    }
    
  }
  
}
