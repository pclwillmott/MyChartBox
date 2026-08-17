//
//  UpdateVC.swift
//  MyChartBox
//
//  Created by Paul Willmott on 13/12/2020.
//  Copyright © 2020 Paul Willmott. All rights reserved.
//

import Foundation
import Cocoa

class UpdateVC: NSViewController, NSWindowDelegate {

  override func viewDidLoad() {
      
    super.viewDidLoad()
    
    cboBaseInterval.stringValue = UserDefaults.standard.string(forKey: DEFAULT.BASE_INTERVAL) ?? "120 seconds"

    cboVariance.stringValue = UserDefaults.standard.string(forKey: DEFAULT.VARIANCE) ?? "20 seconds"
    
    cboMethod.stringValue = UserDefaults.standard.string(forKey: DEFAULT.METHOD) ?? "Random"

    cboMaxLoads.stringValue = UserDefaults.standard.string(forKey: DEFAULT.MAXLOADS) ?? "1"
    
    cboChart.stringValue = UserDefaults.standard.string(forKey: DEFAULT.CHART) ?? "Singles"
    
  }
  
  func close() {
    
    UserDefaults.standard.set(cboBaseInterval.stringValue, forKey: DEFAULT.BASE_INTERVAL)
    UserDefaults.standard.set(cboVariance.stringValue, forKey: DEFAULT.VARIANCE)
    UserDefaults.standard.set(cboMethod.stringValue, forKey: DEFAULT.METHOD)
    UserDefaults.standard.set(cboMaxLoads.stringValue, forKey: DEFAULT.MAXLOADS)
    UserDefaults.standard.set(cboChart.stringValue, forKey: DEFAULT.CHART)

    stopModal()
    self.view.window?.close()
  }
  
  func windowShouldClose(_ sender: NSWindow) -> Bool {
    close()
    return true
  }
  
  override func viewDidAppear() {
    self.view.window!.delegate = self
  }
  
  @IBOutlet weak var btnUpdate: NSButton!
  
  @IBOutlet weak var btnCancel: NSButton!
  
  @IBOutlet weak var cboBaseInterval: NSComboBox!
  
  @IBOutlet weak var cboMethod: NSComboBox!
  
  @IBOutlet weak var cboChart: NSComboBox!
  
  @IBOutlet weak var cboVariance: NSComboBox!
  
  @IBOutlet weak var cboMaxLoads: NSComboBox!
  
  @IBOutlet weak var barProgress: NSProgressIndicator!
  
  @IBOutlet weak var lblProgress: NSTextField!
  
  var timer : Timer?
  
  func startTimer() {
    
    let baseLookup : [String:Int] = [
      "30 seconds" : 30,
      "45 seconds" : 45,
      "60 seconds" : 60,
      "90 seconds" : 90,
      "120 seconds" : 120,
      "240 seconds" : 240,
    ]
    
    let baseInterval = baseLookup[cboBaseInterval.stringValue]!
    
    let varianceLookup : [String:Int] = [
      "10 seconds" : 10,
      "15 seconds" : 15,
      "20 seconds" : 20,
    ]
    
    let variance = varianceLookup[cboVariance.stringValue]!
    
    let randomNumber = baseInterval + Int.random(in: 0...variance)
    
    timer = Timer.scheduledTimer(timeInterval: Double(randomNumber), target: self, selector: #selector(runCode), userInfo: nil, repeats: false)
  }
  
  var cancel = false
  
  var last_number : Int = 1;
  
  var loadCount : Int = 0
 
  var missing : [Int] = []
  
  var chartType : ChartType = .singles
  
  private func setupScoop() {
  
    chartType = cboChart.stringValue == "Singles" ? .singles : .albums
    
    let lastNumber = chartType == .singles ? lastPublishedChart() : lastPublishedAlbumChart()
 
    for chartNumber in (0 ... lastNumber).reversed() {
      
      if let datePublished = chartType == .singles ? chartPublishDate(chartNumber: chartNumber) : albumChartPublishDate(chartNumber: chartNumber), entryCount(chartType: chartType, date: datePublished) == 0 {
      
        missing.append(chartNumber)
      
        if missing.count == Int(cboMaxLoads.intValue) {
          break
        }
      }
      
    }
    
    if cboMethod.stringValue == "Random" {
      missing.shuffle()
    }
    
    barProgress.maxValue = Double(missing.count)
    barProgress.minValue = 0.0
    
    runCode()
    
  }
  
  @objc func runCode() {
    
    let chartNumber = missing.removeFirst()
    
    let datePublished = chartPublishDate(chartNumber: chartNumber)!
    
    print("\(chartNumber) \(datePublished)")
    
//    getChart(chartType: chartType, date: datePublished)
    
    barProgress.doubleValue += 1.0
    
    lblProgress.stringValue = "\(barProgress.doubleValue) of \(barProgress.maxValue)"
    
    if !cancel && !missing.isEmpty {
      startTimer()
    }
    else {
      btnUpdate.isEnabled = true
    }
    
  }

  @IBAction func btnUpdate(_ sender: NSButton) {
    barProgress.isHidden = false
    lblProgress.isHidden = false
    btnUpdate.isEnabled = false
    cancel = false
    setupScoop()
  }
  
  @IBAction func btnCancel(_ sender: NSButton) {
    cancel = true
    timer?.invalidate()
    close()
  }
  
}
