//
//  AppDelegate.swift
//  MyChartBox
//
//  Created by Paul Willmott on 05/07/2020.
//  Copyright © 2020 Paul Willmott. All rights reserved.
//

import Cocoa

@NSApplicationMain
class AppDelegate: NSObject, NSApplicationDelegate {

  // Application Control Functions
  
  func applicationDidFinishLaunching(_ aNotification: Notification) {
    // Insert code here to initialize your application
    
    let appFolder  = "/MyChartBox"
    let libFolder  = "/MyChartBox Library"
    let dataFolder = "/MyChartBox Database"
    
    if let _ = UserDefaults.standard.string(forKey: DEFAULT.VERSION) {
    }
    else {
      
      UserDefaults.standard.set("Version 1.0", forKey: DEFAULT.VERSION)
      
      let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true) as [String]
      
      UserDefaults.standard.set(paths[0] + appFolder + dataFolder, forKey: DEFAULT.DATABASE_PATH)
      
      UserDefaults.standard.set(paths[0] + appFolder + libFolder,  forKey: DEFAULT.LIBRARY_PATH)
      
      UserDefaults.standard.set("Top 40", forKey: DEFAULT.TOP_LIMIT)
      
      UserDefaults.standard.set(true, forKey: DEFAULT.ANNOUNCER)

      UserDefaults.standard.set(false, forKey: DEFAULT.SHUFFLE)

      UserDefaults.standard.set(RepeatMode.Off.rawValue, forKey: DEFAULT.REPEAT)
      
      UserDefaults.standard.set("1952", forKey: DEFAULT.SHUFFLE_FROM)
      UserDefaults.standard.set("TODAY", forKey: DEFAULT.SHUFFLE_TO)

    }
    
    let shuffle = UserDefaults.standard.bool(forKey: DEFAULT.SHUFFLE)
    
    shuffleOn.state = (shuffle) ? .on : .off
    shuffleOff.state = (shuffle) ? .off : .on
    
    repeatAll.state = .off
    repeatOff.state = .off
    repeatOne.state = .off
    
    let repeatMode = RepeatMode(rawValue:UserDefaults.standard.integer(forKey: DEFAULT.REPEAT))
    
    switch repeatMode {
    case .All:
      repeatAll.state = .on
    case .One:
      repeatOne.state = .on
    case .Off:
      repeatOff.state = .on
    case .none:
      break
    }
    
 //   decode2024()
  
    /*
    do {
      let path = "/Users/paul/Desktop/CHARTS/DUMP.json"

      let data = try JSONEncoder().encode(latestDate(chartId: 1))
      let url = URL(fileURLWithPath: path)
      try data.write(to: url)
    } catch {
      print("Error saving JSON: \(error)")
    }
    */
    
 //   getProducts(chartType: .singles)
    
    // 11 Aug 2023 #91 missing
    
//    let dateFormatter = ISO8601DateFormatter()
//    dateFormatter.timeZone = utcTimeZone
// 3 August 2023 - 9 August 2023 #52
//    let chartDate = dateFormatter.date(from:"2023-04-11T00:00:00Z")!
    
//    let x = createMissingEntry(chartType: .singles, chartDate: chartDate, position: 52)

    // MARK: This code transfers from old tables to new tables, run 13 Dec 2026
    /*
    var number = 0
    
    var sLast = ""
    var titles : [String] = []
    var duplicate = false

    for item in ChartItem.getChartItems(chartType: .singles) {
      
      var labelId : Int?
      if let labelName = item.label {
        let label = Label(ukChartName: labelName)
        labelId = label.labelId
      }
      
      if let artist = item.artist, let title = item.title, let chartNumber = item.chartNumber, let position = item.position, let subPosition = item.subPosition {

        let sNew = "\(chartNumber) \(position)"
        
        let sNewTitle = "\(artist) \(title)"
        
        if sNew != sLast {
          titles.removeAll()
          duplicate = false
        }
        else {
          for title in titles {
            if title == sNewTitle {
              duplicate = true
            }
          }
        }
        
        titles.append(sNewTitle)
        
        sLast = sNew

        if !duplicate {
          
          let occChartEntry = OCCChartEntry(chartId: .singles, chartArtist: artist, chartTitle: title, chartNumber: chartNumber, position: position, subPosition: subPosition)
          
          occChartEntry.catalogueNumber = item.catalogueNumber
          occChartEntry.labelId = labelId
          occChartEntry.lastPosition = item.lastPosition
          occChartEntry.peakPosition = item.peakPosition
          occChartEntry.weeksOnChart = item.weeksOnChart
          occChartEntry.save()
          
          if item.lastPosition == nil {
            print("\(occChartEntry.chartNumber)-\(occChartEntry.position) \(occChartEntry.chartDate) - lastPosition is nil")
          }
          
          number += 1
          
        }
        
      }
      else {
        print("Key Data Nil: \(item.artist) \(item.title) \(item.chartNumber) \(item.position) \(item.subPosition)")
      }
    }
    
    print("\(number) records saved!") // 300350 records saved! // 300346 records saved!
    */
    
    let history = ChartHistory(chartType: .singles)
    
    func check(chartNumber:Int, position:Int, artist:String, title:String, catalogueNumber:String) -> [Int]? {
      
      if position < 0 {
        return [position]
      }
      
      if chartNumber < 0 {
        print("Invalid chart number \(position)")
        return nil
      }
      
      guard let week = history.lookup[chartNumber] else {
        print("week not found")
        return nil
      }
      
      let items = week.findAllMatches(position: position)
      
      if items.isEmpty {
        print("items isEmpty \(position)")
        return nil
      }

      var index = 0

      if items.count > 1 {
        index = -1
        for item in items {
          if (item.chartArtist == artist && item.chartTitle == title) || item.catalogueNumber == catalogueNumber {
            index = item.subPosition
            break
          }
        }
        if index == -1 {
          for item in items {
            print("\(item.chartArtist) \(item.chartTitle)")
          }
          print("more than 1 subPosition and no match")
          return nil
        }
      }
      
      let item = items[index]
      
      if var result = check(chartNumber: item.chartNumber - 1, position: item.lastPosition!, artist: item.chartArtist, title:item.chartTitle, catalogueNumber: item.catalogueNumber!) {
        result.append(position)
        return result
      }
      
      return nil
      
    }
    
    var passed = 0
    var failed = 0
    
    var fails : [String] = []
    
    for week in history.chartWeeks.reversed() {
      
      for item in week.chartItems {
        
        if let list = check(chartNumber: item.chartNumber, position: item.position, artist: item.chartArtist, title: item.chartTitle, catalogueNumber: item.catalogueNumber!) {
          passed += 1
        }
        else {
          let fail = "\(item.chartArtist) \(item.chartTitle) \(item.catalogueNumber!)"
          var found = false
          for test in fails {
            if test == fail {
              found = true
              break
            }
          }
          if !found {
            fails.append(fail)
          }
          failed += 1
          print("\(item.chartDate) \(item.chartArtist) \(item.chartTitle) \(item.position) \(item.lastPosition) \(item.catalogueNumber)")
        }
        
      }
      
    }
    
    for fail in fails {
      print("\(fail)")
    }
    
    print("\npassed: \(passed) failed: \(failed) fails: \(fails.count)")
    
    for week in history.chartWeeks.reversed() {
      
      for item in week.chartItems {
        
        if item.catalogueNumber == "DB4484" {
          print("\(item.occChartEntryId) \(item.chartDate) \(item.chartArtist) \(item.chartTitle) \(item.labelId!) \(item.catalogueNumber!) \(item.lastPosition!) \(item.position))")
        }
      }
      
    }
    
    /*
    for week in history.chartWeeks {
      for item in week.chartItems {
        print("\(item.chartDate) \(item.chartNumber) \(item.position)-\(item.subPosition) \(item.chartArtist) \(item.chartTitle)")
      }
    }
     */
    /*
    for week in history.chartWeeks {
 
      var sLast = ""
      var titles : [String] = []
      var duplicate = false
      for item in week.chartItems {
        let sNew = "\(item.chartNumber) \(item.position)"
        let sNewTitle = "\(item.chartArtist) \(item.chartTitle)"
        if sNew != sLast {
          titles.removeAll()
          duplicate = false
        }
        else {
          for title in titles {
            if title == sNewTitle {
              print("duplicate: \(sNewTitle)")
              duplicate = true
            }
          }
        }
        titles.append(sNewTitle)
        sLast = sNew
        if duplicate {
          print("\(item.chartDate) \(item.chartNumber) \(item.position)-\(item.subPosition) \(item.chartArtist) \(item.chartTitle)")
          print(titles)
        }
      }
    }
    */
    // Tests for lastPosition > 100
  
    var lastPositions : [Int] = []
   
    for week in history.chartWeeks {
      
      for item in week.chartItems {
        
        var changed = true
        
        switch item.occChartEntryId {
        case 91385: // 1986-03-16 00:00:00 +0000 1740 10 89-0 SURVIVOR I CAN'T HOLD BACK/BURNING HEART A6708
          item.lastPosition = -2
        case 91434: // 1986-03-23 00:00:00 +0000 1741 112 38-0 SURVIVOR BURNING HEART A6708
          item.lastPosition = 23
        case 91476: // 1986-03-23 00:00:00 +0000 1741 112 80-0 SURVIVOR I CAN'T HOLD BACK/BURNING HEART A6708
          item.lastPosition = 89
        case 91545: // 1986-03-30 00:00:00 +0000 1742 118 49-0 SURVIVOR BURNING HEART A6708
          item.lastPosition = 38
        case 91588: // 1986-03-30 00:00:00 +0000 1742 118 92-0 SURVIVOR I CAN'T HOLD BACK/BURNING HEART A6708
          item.lastPosition = 80
        case 91664: // 1986-04-06 00:00:00 +0000 1743 141 68-0 SURVIVOR BURNING HEART A6708
          item.lastPosition = 49
          
        case 149788: // 1998-02-08 00:00:00 +0000 2361 -2 90-0 RUN-D.M.C. VS JASON NEVINS IT'S LIKE THAT SM90652
          item.catalogueNumber = "6652932"
          item.labelId = 5
        case 149984: // 1998-02-22 00:00:00 +0000 2363 70 86-0 RUN-D.M.C. VS JASON NEVINS IT'S LIKE THAT SM090652
          item.lastPosition = -2
        case 150061: // 1998-03-01 00:00:00 +0000 2364 151 63-0 RUN-D.M.C. VS JASON NEVINS IT'S LIKE THAT 6652932
          item.lastPosition = 65
        case 150077: // 1998-03-01 00:00:00 +0000 2364 151 79-0 RUN-D.M.C. VS JASON NEVINS IT'S LIKE THAT SM090652
          item.lastPosition = 86
        case 150163: // 1998-03-08 00:00:00 +0000 2365 142 65-0 RUN-D.M.C. VS JASON NEVINS IT'S LIKE THAT SM090652
          item.lastPosition = 79
        case 150179: // 1998-03-08 00:00:00 +0000 2365 142 81-0 RUN-D.M.C. VS JASON NEVINS IT'S LIKE THAT 6652932
          item.lastPosition = 63
        case 150199: // 1998-03-15 00:00:00 +0000 2366 146 1-0 RUN-D.M.C. VS JASON NEVINS IT'S LIKE THAT SM90652
          item.lastPosition = -2

        case 97791: // 1987-06-07 00:00:00 +0000 1804 6 95-0 WET WET WET WISHING I WAS LUCKY {12'' DOUBLE PACK} JEWEL3 366
          item.lastPosition = -2
        case 97811: // 1987-06-14 00:00:00 +0000 1805 105 15-0 WET WET WET WISHING I WAS LUCKY JEWEL3 366
          item.lastPosition = 10
          
        case 135369: // 1995-05-07 00:00:00 +0000 2217 1 71-0 OASIS SOME MIGHT SAY CRE204T 312
          item.lastPosition = -2
        case 135403: // 1995-05-14 00:00:00 +0000 2218 73 5-0 OASIS SOME MIGHT SAY CRESCD204 312
          item.lastPosition = 2
        case 135495: // 1995-05-14 00:00:00 +0000 2218 73 97-0 OASIS SOME MIGHT SAY CRE204T 312
          item.lastPosition = 71
        case 135515: // 1995-05-21 00:00:00 +0000 2219 102 17-0 OASIS SOME MIGHT SAY CRESCD204 312
          item.lastPosition = 5

        case 240674: // 2015-07-05 00:00:00 +0000 3269 102 76-0 KANYE WEST FT JAMIE FOXX GOLD DIGGER USUM70500143 37
          item.lastPosition = -1
          
        case 240687: // 2015-07-05 00:00:00 +0000 3269 154 89-0 PALOMA FAITH ONLY LOVE CAN HURT LIKE THIS GBARL1301427 1
          item.lastPosition = -1

        case 240695: // 2015-07-05 00:00:00 +0000 3269 127 97-0 MIGUEL FT WALE COFFEE (F***ING) USRC11500698 939
          item.lastPosition = -2

        case 240696: // 2015-07-05 00:00:00 +0000 3269 117 98-0 TAYLOR SWIFT BLANK SPACE USCJY1431309 93
          item.lastPosition = -1

        case 240697: // 2015-07-05 00:00:00 +0000 3269 130 99-0 YEARS & YEARS DESIRE GBUM71405090 35
          item.lastPosition = -1

        case 240698: // 2015-07-05 00:00:00 +0000 3269 108 100-0 NICO & VINZ AM I WRONG USWB11304681 42
          item.lastPosition = -1

        case 127031: // 1993-08-22 00:00:00 +0000 THE SPIN DOCTORS LITTLE MISS CAN'T BE WRONG 26 6584892 92 33)
          item.lastPosition = 23
        case 126946: // 1993-08-15 00:00:00 +0000 THE SPIN DOCTORS LITTLE MISS CAN'T BE WRONG 26 6584892 79 23)
          item.lastPosition = 28
        case 126876: // 1993-08-08 00:00:00 +0000 THE SPIN DOCTORS LITTLE MISS CAN'T BE WRONG 26 6584892 35 28)
          item.lastPosition = -2

        case 3275: // 1956-07-06 00:00:00 +0000 MICHAEL HOLLIDAY HOT DIGGITY (DOG ZIGGITY BOOM)/THE GAL WITH THE YALLER SHOES 5 DB3783 33 19)
          item.lastPosition = 14
        case 3239: // 1956-06-29 00:00:00 +0000 MICHAEL HOLLIDAY HOT DIGGITY (DOG ZIGGITY BOOM)/THE GAL WITH THE YALLER SHOES 5 DB3783 28 14)
          item.lastPosition = 15
        case 3244: // 1956-06-29 00:00:00 +0000 MICHAEL HOLLIDAY THE GAL WITH THE YALLER SHOES 5 DB3783 28 19)
          item.lastPosition = 13
        case 3209: // 1956-06-22 00:00:00 +0000 MICHAEL HOLLIDAY HOT DIGGITY (DOG ZIGGITY BOOM)/THE GAL WITH THE YALLER SHOES 5 DB3783 19 15)
          item.lastPosition = -2
          
        case 8186: // 1959-08-21 00:00:00 +0000 DUANE EDDY PETER GUNN 21 HLW8879 33 17)
          item.lastPosition = 12
        case 8195: // 1959-08-21 00:00:00 +0000 DUANE EDDY YEP! 21 HLW8879 33 26)
          item.lastPosition = 21
        case 8151: // 1959-08-14 00:00:00 +0000 DUANE EDDY PETER GUNN 21 HLW8879 29 12)
          item.lastPosition = 11
        case 8160: // 1959-08-14 00:00:00 +0000 DUANE EDDY YEP! 21 HLW8879 29 21)
          item.lastPosition = 18
        case 8120: // 1959-08-07 00:00:00 +0000 DUANE EDDY PETER GUNN 21 HLW8879 26 11)
          item.lastPosition = 9
        case 8127: // 1959-08-07 00:00:00 +0000 DUANE EDDY YEP! 21 HLW8879 26 18)
          item.lastPosition = 17
        case 8087: // 1959-07-31 00:00:00 +0000 DUANE EDDY PETER GUNN 21 HLW8879 28 9)
          item.lastPosition = 8
        case 8095: // 1959-07-31 00:00:00 +0000 DUANE EDDY YEP! 21 HLW8879 28 17)
          item.lastPosition = 20
        case 8067: // 1959-07-24 00:00:00 +0000 DUANE EDDY YEP! 21 HLW8879 6 20)
          item.lastPosition = -2
          
        case 10292: // 1960-08-25 00:00:00 +0000 BERT WEEDON APACHE 583 JAR415 31 47)
          item.lastPosition = 29
        case 10224: // 1960-08-18 00:00:00 +0000 BERT WEEDON APACHE 583 JAR415 27 29)
          item.lastPosition = 24
        case 10169: // 1960-08-11 00:00:00 +0000 BERT WEEDON APACHE 583 JAR415 15 24)
          item.lastPosition = -1
        case 10089: // 1960-07-28 00:00:00 +0000 BERT WEEDON APACHE 583 JAR415 35 44)
          item.lastPosition = -2

        default:
          changed = false
        }
        
        if changed {
          item.save()
        }
        
        if let last = item.lastPosition, last > 100 {
          print("\(item.occChartEntryId) \(item.chartDate) \(item.chartNumber) \(last) \(item.position)-\(item.subPosition) \(item.chartArtist) \(item.chartTitle) \(item.catalogueNumber!) \(item.labelId!)")
        }
        
      }
      
    }
    
    
    // FIND MISSING POSITIONS
    /*
    for week in history.chartWeeks {
      var lastPosition = 0
      for item in week.chartItems {
        if item.position != lastPosition + 1 {
          while item.position > lastPosition + 1 {
            print("\(week.chartDate!) position \(lastPosition + 1) missing")
            lastPosition += 1
          }
        }
        lastPosition = item.position
      }
    }
     */
    
  }
  
  @IBAction func nextChartDate(_ sender: Any) {
    
    var completed : Set<Int> = []
    
    var maxKey = -1
    
    clearCounts(chartType: .singles)
    setupCounts(chartType: .singles)
    
    for (key, value) in singlesChartCounts {
      if value > 0 {
        completed.insert(key)
        maxKey = max(maxKey, key)
      }
    }
    
    var test : Set<Int> = []
    
    for index in 0...maxKey {
      test.insert(index)
    }
    
    var missing = test.subtracting(completed)
    
    var results : [Int] = []
    
    for miss in missing {
      results.append(miss)
    }
    
    results.append(maxKey + 1)
    
    results.sort {$0 <= $1}

    var message = ""
    
    if let chartNumber = results.first, let chartDate = chartPublishDate2(chartType: .singles, chartNumber: chartNumber), chartDate < normalizeDate(localDate: Date()) {
      
      var calendar = Calendar.init(identifier: Calendar.Identifier.gregorian)
      calendar.timeZone = utcTimeZone
      
      let df = DateFormatter()
      df.calendar = calendar
      df.dateStyle = .medium
      df.timeStyle = .none
      df.timeZone = utcTimeZone

      message += "\(df.string(from: chartDate))"
      
    }
    else {
      message += "Up To Date"
    }
    
    var alert = NSAlert()
    
    alert.messageText = "UK Singles Chart"
    alert.informativeText = message
    alert.addButton(withTitle: String(localized: "OK"))
    alert.alertStyle = .informational
    
    alert.runModal()

    completed = []
    
    maxKey = -1
    
    clearCounts(chartType: .albums)
    setupCounts(chartType: .albums)
    
    for (key, value) in albumsChartCounts {
      if value > 0 {
        completed.insert(key)
        maxKey = max(maxKey, key)
      }
    }
    
    test = []
    
    for index in 0...maxKey {
      test.insert(index)
    }
    
    missing = test.subtracting(completed)
    
    results = []
    
    for miss in missing {
      results.append(miss)
    }
    
    results.append(maxKey + 1)
    
    results.sort {$0 <= $1}
    
    message = ""
    
    if let chartNumber = results.first, let chartDate = chartPublishDate2(chartType: .albums, chartNumber: chartNumber), chartDate < normalizeDate(localDate: Date()) {
      
      var calendar = Calendar.init(identifier: Calendar.Identifier.gregorian)
      calendar.timeZone = utcTimeZone
      
      let df = DateFormatter()
      df.calendar = calendar
      df.dateStyle = .medium
      df.timeStyle = .none
      df.timeZone = utcTimeZone

      message += "\(df.string(from: chartDate))"
      
    }
    else {
      message += "Up To Date"
    }
    
    alert = NSAlert()
    
    alert.messageText = "UK Albums Chart"
    alert.informativeText = message
    alert.addButton(withTitle: String(localized: "OK"))
    alert.alertStyle = .informational
    
    alert.runModal()

  }
  
  // Outlets
  
  @IBOutlet weak var play: NSMenuItem!
  @IBOutlet weak var stop: NSMenuItem!
  @IBOutlet weak var next: NSMenuItem!
  @IBOutlet weak var previous: NSMenuItem!
  
  // Artists Menu Actions
  
  // Charts Menu Actions
  
  @IBAction func playAction(_ sender: NSMenuItem) {
    if let window = NSApp.keyWindow, let vc = window.contentViewController  {
      let playerView = vc as! PlayerViewDelegate
      let playerControl = playerView.playerControlInstance()
      playerControl.play()
    }
  }
  
  @IBAction func stopAction(_ sender: NSMenuItem) {
    if let window = NSApp.keyWindow, let vc = window.contentViewController  {
      let playerView = vc as! PlayerViewDelegate
      let playerControl = playerView.playerControlInstance()
      playerControl.stop()
    }
  }
  
  @IBAction func nextAction(_ sender: NSMenuItem) {
    if let window = NSApp.keyWindow, let vc = window.contentViewController  {
      let playerView = vc as! PlayerViewDelegate
      let playerControl = playerView.playerControlInstance()
      playerControl.forwards()
    }
  }
  
  @IBAction func previousAction(_ sender: NSMenuItem) {
    if let window = NSApp.keyWindow, let vc = window.contentViewController  {
      let playerView = vc as! PlayerViewDelegate
      let playerControl = playerView.playerControlInstance()
      playerControl.backwards()
    }
  }
  
  @IBAction func volumeUpAction(_ sender: NSMenuItem) {
    if let window = NSApp.keyWindow, let vc = window.contentViewController  {
      let playerView = vc as! PlayerViewDelegate
      let playerControl = playerView.playerControlInstance()
      playerControl.volumeUp()
    }
  }
  
  @IBAction func volumeDownAction(_ sender: NSMenuItem) {
    if let window = NSApp.keyWindow, let vc = window.contentViewController  {
      let playerView = vc as! PlayerViewDelegate
      let playerControl = playerView.playerControlInstance()
      playerControl.volumeDown()
    }
  }
  
  @IBAction func volumeResetAction(_ sender: NSMenuItem) {
    if let window = NSApp.keyWindow, let vc = window.contentViewController  {
      let playerView = vc as! PlayerViewDelegate
      let playerControl = playerView.playerControlInstance()
      playerControl.volumeReset()
    }
  }
  
  // Unsorted

  @IBAction func preferencesClick(_ sender: NSMenuItem) {
    preferences()
  }
  
  func applicationWillTerminate(_ aNotification: Notification) {
    // Insert code here to tear down your application
  }
  
  @IBAction func djPlay(_ sender: NSMenuItem) {
    if #available(OSX 10.14, *) {
      if let window = NSApp.keyWindow, let vc = window.contentViewController  {
        let playerView = vc as! PlayerViewDelegate
        let playerControlPlus = playerView.playerControlInstance()
        playerControlPlus.play()
      }
    }
  }
  
  @IBAction func djStop(_ sender: NSMenuItem) {
    if #available(OSX 10.14, *) {
      if let window = NSApp.keyWindow, let vc = window.contentViewController  {
        let djVC = vc as! DJController
        djVC.djStop()
      }
    }
  }
  
  @IBAction func djNext(_ sender: NSMenuItem) {
    if #available(OSX 10.14, *) {
      if let window = NSApp.keyWindow, let vc = window.contentViewController  {
        let djVC = vc as! DJController
        djVC.djFastForward()
      }
    }
  }
  
  @IBAction func djRewind(_ sender: NSMenuItem) {
    if #available(OSX 10.14, *) {
      if let window = NSApp.keyWindow, let vc = window.contentViewController  {
        let djVC = vc as! DJController
        djVC.djRewind()
      }
    }
  }
  
  @IBAction func shuffleOnClick(_ sender: NSMenuItem) {
    shuffleOn.state = .on
    shuffleOff.state = .off
    UserDefaults.standard.set(true, forKey: DEFAULT.SHUFFLE)
    /*
    repeatAll.state = .off
    repeatOff.state = .on
    repeatOne.state = .off
    UserDefaults.standard.set(RepeatMode.Off.rawValue, forKey: DEFAULT.REPEAT)
 */
  }
  
  @IBOutlet weak var shuffleOn: NSMenuItem!
  
  @IBAction func shuffleOffClick(_ sender: NSMenuItem) {
    shuffleOn.state = .off
    shuffleOff.state = .on
    UserDefaults.standard.set(false, forKey: DEFAULT.SHUFFLE)
  }
  
  @IBOutlet weak var shuffleOff: NSMenuItem!
  
  @IBAction func repeatOffClick(_ sender: NSMenuItem) {
    repeatAll.state = .off
    repeatOff.state = .on
    repeatOne.state = .off
    UserDefaults.standard.set(RepeatMode.Off.rawValue, forKey: DEFAULT.REPEAT)
  }
  
  @IBOutlet weak var repeatOff: NSMenuItem!
  
  @IBAction func repearAllClick(_ sender: NSMenuItem) {
    repeatAll.state = .on
    repeatOff.state = .off
    repeatOne.state = .off
    UserDefaults.standard.set(RepeatMode.All.rawValue, forKey: DEFAULT.REPEAT)
    /*
    shuffleOn.state = .off
    shuffleOff.state = .on
    UserDefaults.standard.set(false, forKey: DEFAULT.SHUFFLE)
 */
  }
  
  @IBOutlet weak var repeatAll: NSMenuItem!
  
  @IBAction func repeatOneClick(_ sender: NSMenuItem) {
    repeatAll.state = .off
    repeatOff.state = .off
    repeatOne.state = .on
    UserDefaults.standard.set(RepeatMode.One.rawValue, forKey: DEFAULT.REPEAT)
    /*
    shuffleOn.state = .off
    shuffleOff.state = .on
    UserDefaults.standard.set(false, forKey: DEFAULT.SHUFFLE)
 */
  }
  
  @IBAction func controlsClick(_ sender: Any) {
  }
  
  
  @IBOutlet weak var repeatOne: NSMenuItem!
  
  @IBAction func artistsClick(_ sender: NSMenuItem) {
    artistView()
  }
  
  @IBAction func mnuUpdate(_ sender: Any) {
    updateView()
  }
  
  @IBAction func mnuReadFile(_ sender: Any) {
    
    let panel = NSOpenPanel()
    panel.allowsMultipleSelection = false
    panel.canChooseDirectories = false
    
    if panel.runModal() == .OK, let url = panel.url {
      
      let parserDelegate = ParserDelegate()

      let parser = ChartParser()
      parser.delegate = parserDelegate
      parser.parse(path: url.path())

      if parserDelegate.allOK {
        
        for entry in parserDelegate.chart {
          
          let chart = Chart(chartType: entry.chartType!)
          
          let artist = Artist(ukChartName: entry.dataArtist!, idNumber: entry.artistIDNumber, idName: entry.artistIDName)
          
          artist.save()
          
          let label = Label(ukChartName: entry.label!)
          
          let chartListing = ChartListing(chartType: chart.chartType, artistId: artist.artistId, ukChartTitle: entry.dataTitle!, labelId: label.labelId, catalogueNumber: entry.catalogueNumber, productType: "SINGLE", songIDName: entry.songIDName, firstChartDate: entry.firstChartDate)
          
          chartListing.save()
          
          let chartEntry = ChartEntry(chartListingId: chartListing.chartListingId, chartDate: entry.chartDate!, position: "\(entry.position!)", lastPosition: entry.lastPosition ?? "New", highestPosition: entry.highestPosition!, weeksOnChart: entry.weeksOnChart!)
          
          chartEntry.save()

        }
        
        clearCounts(chartType: parserDelegate.chart[0].chartType!)
        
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
   
  @IBAction func mnuAssociateClick(_ sender: Any) {
    associate()
  }
  
  @IBAction func mnuArtistsSinglesClick(_ sender: Any) {
    artistSinglesPlayer()
  }
  
  @IBAction func mnuArtistsAlbumsClick(_ sender: Any) {
    artistAlbumsPlayer()
  }
  
  @IBAction func mnuChartsSinglesClick(_ sender: Any) {
    chartSinglesPlayer()
  }
  
  @IBAction func mnuChartsAlbumsClick(_ sender: Any) {
    chartAlbumsPlayer()
  }
  
}

public func getMenuItem(tag:Int) -> NSMenuItem? {
  let mainMenu = NSApplication.shared.mainMenu!
  for item in mainMenu.items {
    if let appMenu = item.submenu {
      for menuItem in appMenu.items {
        if menuItem.tag == tag {
          return menuItem
        }
      }
    }
  }
  return nil
}
