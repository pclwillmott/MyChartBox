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
    
    OCCChartEntry.delete(occChartEntryId: 32365)
    OCCChartEntry.delete(occChartEntryId: 51428)
    OCCChartEntry.delete(occChartEntryId: 33028)
    OCCChartEntry.delete(occChartEntryId: 159675)
    OCCChartEntry.delete(occChartEntryId: 33019)
    OCCChartEntry.delete(occChartEntryId: 159688)
    
//    OCCChartEntry.deleteChartWeek(chartType: .singles, chartNumber: 2460)
//    OCCChartEntry.deleteChartWeek(chartType: .singles, chartNumber: 3565)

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

      var index = -1

      var temp = 0
      
      for item in items {
        if (item.chartArtist == artist || item.chartTitle == title) || item.catalogueNumber == catalogueNumber {
          index = temp
          break
        }
        temp += 1
      }
      
      if index == -1 {
        for item in items {
          print("\(item.chartArtist) \(item.chartTitle)")
        }
        print("more than 1 subPosition and no match")
        return nil
      }

      if index >= items.count {
        for item in items {
          print("\(item.chartArtist) \(item.chartTitle) \(item.catalogueNumber) \(item.position) \(item.subPosition)")
        }
        print("index overflow \(index)")
        return nil
      }
      let item = items[index]
      
      if var result = check(chartNumber: item.chartNumber - 1, position: item.lastPosition!, artist: item.chartArtist, title:item.chartTitle, catalogueNumber: item.catalogueNumber!) {
        result.append(position)
        return result
      }
      
      return nil
      
    }

    var nameCounts : [String:Int] = [:]
    
    func bestNormalizedArtistName(chartNumber:Int, position:Int, artist:String, title:String, catalogueNumber:String) -> String? {
      
      if position < 0 {
        var maxName = ""
        var maxCount = 0
        for (name, count) in nameCounts {
    //      print(name)
          if count > maxCount {
            maxCount = count
            maxName = name
          }
        }
        return maxName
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
      
      let item = items[index]
      
      let test = item.normalizedArtist
      if let count = nameCounts[test] {
        nameCounts[test] = count + 1
      }
      else {
        nameCounts[test] = 1
      }
      
      if let result = bestNormalizedArtistName(chartNumber: item.chartNumber - 1, position: item.lastPosition!, artist: item.chartArtist, title:item.chartTitle, catalogueNumber: item.catalogueNumber!) {
        item.selectedNormalizedArtist = result
        return result
      }
      
      return nil
      
    }
    
    // Code for finding broken lastPosition lists
    
    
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
          print("\(item.chartDate) \(item.chartNumber) \(item.chartArtist) \(item.chartTitle) \(item.position) \(item.lastPosition) \(item.catalogueNumber)")
        }
        
      }
      
    }
    
    for fail in fails {
      print("\(fail)")
    }
    
    print("\npassed: \(passed) failed: \(failed) fails: \(fails.count)")
    
    
    /*
    for week in history.chartWeeks.reversed() {
      for item in week.chartItems {
        nameCounts.removeAll()
        if item.selectedNormalizedArtist == "", let result = bestNormalizedArtistName(chartNumber: item.chartNumber, position: item.position, artist: item.chartArtist, title: item.chartTitle, catalogueNumber: item.catalogueNumber!) {
      //    print(result)
        }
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

        case 10296: // 1960-09-01 00:00:00 +0000 THE SHADOWS APACHE 5 DB4484 48 1)
          item.lastPosition = 1
        case 10246: // 1960-08-25 00:00:00 +0000 THE SHADOWS APACHE 5 DB4484 31 1)
          item.lastPosition = 2
        case 10197: // 1960-08-18 00:00:00 +0000 THE SHADOWS APACHE 5 DB4484 27 2)
          item.lastPosition = 3
        case 10110: // 1960-08-04 00:00:00 +0000 THE SHADOWS APACHE 5 DB4484 58 15)
          item.lastPosition = 14

        case 32418: // 1969-02-19 00:00:00 +0000 849 THE SCAFFOLD LILY THE PINK 15 R5734 39 22)
          item.lastPosition = 20
          
        case 126992: // 1993-08-15 00:00:00 +0000 2127 THE SPIN DOCTORS TWO PRINCES 26 6591452 79 69)
          item.lastPosition = 51
          
        case 51452: // 1976-06-13 00:00:00 +0000 1231 SHANGRI-LAS LEADER OF THE PACK {1976} 104 CS1009/CONTEMPO CS7032 90 21)
          item.lastPosition = 43

        case 33076: // 1969-05-21 00:00:00 +0000 862 BOOKER T AND THE MG'S TIME IS TIGHT 177 119 61 27)
          item.lastPosition = 31

        case 7439: // 1959-02-27 00:00:00 +0000 328 FOUR ACES THE WORLD OUTSIDE 25 05773 29 24)
          item.lastPosition = 29
        case 7414: // 1959-02-20 00:00:00 +0000 327 FOUR ACES THE WORLD OUTSIDE 22 POP559 40 29)
          item.lastPosition = 18
          item.catalogueNumber = "05773"
        case 7373: // 1959-02-13 00:00:00 +0000 326 FOUR ACES THE WORLD OUTSIDE 25 05773 41 18)
          item.lastPosition = 23
        case 7348: // 1959-02-06 00:00:00 +0000 325 FOUR ACES THE WORLD OUTSIDE 25 05773 47 23)
          item.lastPosition = 27
        case 7322: // 1959-01-30 00:00:00 +0000 324 FOUR ACES THE WORLD OUTSIDE 25 05773 50 27)
          item.lastPosition = 29
        case 7293: // 1959-01-23 00:00:00 +0000 323 FOUR ACES THE WORLD OUTSIDE 25 05773 29 29)
          item.lastPosition = -2

        case 7378: // 1959-02-13 00:00:00 +0000 326 RONNIE HILTON WITH THE MICHAEL SAMMES SINGERS THE WORLD OUTSIDE 22 POP559 41 22)
          item.lastPosition = 18
        case 7344: // 1959-02-06 00:00:00 +0000 325 RONNIE HILTON WITH THE MICHAEL SAMMES SINGERS THE WORLD OUTSIDE 22 POP559 47 18)
          item.lastPosition = 20
        case 7315: // 1959-01-30 00:00:00 +0000 324 RONNIE HILTON WITH THE MICHAEL SAMMES SINGERS THE WORLD OUTSIDE 22 POP559 50 20)
          item.lastPosition = 21

        case 5156: // 1957-09-13 00:00:00 +0000 252 CHARLIE GRACIE I LOVE YOU SO MUCH IT HURTS 21 HLU8467 29 28)
          item.lastPosition = 20
        case 5116: // 1957-09-06 00:00:00 +0000 251 CHARLIE GRACIE I LOVE YOU SO MUCH IT HURTS 21 HLU8467 14 20)
          item.lastPosition = -2

        case 5457: // 1957-11-22 00:00:00 +0000 262 CHARLIE GRACIE I LOVE YOU SO MUCH IT HURTS/WANDERIN' EYES 21 HLU8467 20 30)
          item._chartTitle = "WANDERIN' EYES"
        case 5418: // 1957-11-15 00:00:00 +0000 261 CHARLIE GRACIE I LOVE YOU SO MUCH IT HURTS/WANDERIN' EYES 21 HLU8467 11 20)
          item._chartTitle = "WANDERIN' EYES"
        case 5378: // 1957-11-08 00:00:00 +0000 260 CHARLIE GRACIE I LOVE YOU SO MUCH IT HURTS/WANDERIN' EYES 21 HLU8467 11 11)
          item._chartTitle = "WANDERIN' EYES"
        case 5348: // 1957-11-01 00:00:00 +0000 259 CHARLIE GRACIE I LOVE YOU SO MUCH IT HURTS/WANDERIN' EYES 21 HLU8467 6 11)
          item._chartTitle = "WANDERIN' EYES"
        case 5313: // 1957-10-25 00:00:00 +0000 258 CHARLIE GRACIE I LOVE YOU SO MUCH IT HURTS/WANDERIN' EYES 21 HLU8467 9 6)
          item._chartTitle = "WANDERIN' EYES"
        case 5286: // 1957-10-18 00:00:00 +0000 257 CHARLIE GRACIE I LOVE YOU SO MUCH IT HURTS/WANDERIN' EYES 21 HLU8467 7 9)
          item._chartTitle = "WANDERIN' EYES"
        case 5255: // 1957-10-11 00:00:00 +0000 256 CHARLIE GRACIE I LOVE YOU SO MUCH IT HURTS/WANDERIN' EYES 21 HLU8467 9 7)
          item._chartTitle = "WANDERIN' EYES"
        case 5226: // 1957-10-04 00:00:00 +0000 255 CHARLIE GRACIE I LOVE YOU SO MUCH IT HURTS/WANDERIN' EYES 21 HLU8467 7 9)
          item._chartTitle = "WANDERIN' EYES"
        case 5194: // 1957-09-27 00:00:00 +0000 254 CHARLIE GRACIE I LOVE YOU SO MUCH IT HURTS/WANDERIN' EYES 21 HLU8467 8 7)
          item._chartTitle = "WANDERIN' EYES"
        case 5165: // 1957-09-20 00:00:00 +0000 253 CHARLIE GRACIE I LOVE YOU SO MUCH IT HURTS/WANDERIN' EYES 21 HLU8467 37 8)
          item._chartTitle = "WANDERIN' EYES"
          item.lastPosition = 9
        case 5136: // 1957-09-13 00:00:00 +0000 252 CHARLIE GRACIE I LOVE YOU SO MUCH IT HURTS/WANDERIN' EYES 21 HLU8467 29 9)
          item._chartTitle = "WANDERIN' EYES"
          item.lastPosition = 9
        case 5105: // 1957-09-06 00:00:00 +0000 251 CHARLIE GRACIE I LOVE YOU SO MUCH IT HURTS/WANDERIN' EYES 21 HLU8467 14 9)
          item._chartTitle = "WANDERIN' EYES"
          item.lastPosition = -2

        case 4547: // 1957-04-26 00:00:00 +0000 232 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 24 24)
          item._chartTitle = "YOU DON'T OWE ME A THING"
          item.lastPosition = 17
        case 4510: // 1957-04-19 00:00:00 +0000 231 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 20 17)
          item._chartTitle = "YOU DON'T OWE ME A THING"
          item.lastPosition = 12
        case 4474: // 1957-04-12 00:00:00 +0000 230 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 25 12)
          item._chartTitle = "YOU DON'T OWE ME A THING"
          item.lastPosition = 14
        case 4446: // 1957-04-05 00:00:00 +0000 229 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 32 14)
          item._chartTitle = "YOU DON'T OWE ME A THING"
          item.lastPosition = 15
          
        case 4417: // 1957-03-29 00:00:00 +0000 228 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 33 15)
          item._chartTitle = "YOU DON'T OWE ME A THING"
          item.lastPosition = 15
        case 4387: // 1957-03-22 00:00:00 +0000 227 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 48 15)
          item._chartTitle = "YOU DON'T OWE ME A THING"
          item.lastPosition = 21
        case 4363: // 1957-03-15 00:00:00 +0000 226 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 44 21)
          item._chartTitle = "YOU DON'T OWE ME A THING"
          item.lastPosition = 20
        case 4332: // 1957-03-08 00:00:00 +0000 225 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 47 20)
          item._chartTitle = "YOU DON'T OWE ME A THING"
          item.lastPosition = 22
        case 4304: // 1957-03-01 00:00:00 +0000 224 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 46 22)
          item._chartTitle = "YOU DON'T OWE ME A THING"
          item.lastPosition = 19
        case 4271: // 1957-02-22 00:00:00 +0000 223 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 15 19)
          item._chartTitle = "YOU DON'T OWE ME A THING"

        case 4178: // 1957-02-01 00:00:00 +0000 220 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 17 16)
          item._chartTitle = "YOU DON'T OWE ME A THING"
        case 4149: // 1957-01-25 00:00:00 +0000 219 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 21 17)
          item._chartTitle = "YOU DON'T OWE ME A THING"
        case 4123: // 1957-01-18 00:00:00 +0000 218 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 -2 21)
          item._chartTitle = "YOU DON'T OWE ME A THING"

        case 4661: // 1957-05-24 00:00:00 +0000 236 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 13 18)
          item._chartTitle = "LOOK HOMEWARD, ANGEL"
          item.lastPosition = 13
        case 4626: // 1957-05-17 00:00:00 +0000 235 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 12 13)
          item._chartTitle = "LOOK HOMEWARD, ANGEL"
          item.lastPosition = 12
        case 4595: // 1957-05-10 00:00:00 +0000 234 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 7 12)
          item._chartTitle = "LOOK HOMEWARD, ANGEL"
          item.lastPosition = 7
        case 4560: // 1957-05-03 00:00:00 +0000 233 JOHNNIE RAY YOU DON'T OWE ME A THING/LOOK HOMEWARD ANGEL 6 PB655 31 7)
          item._chartTitle = "LOOK HOMEWARD, ANGEL"
          item.lastPosition = 7
        case 4530: // 1957-04-26 00:00:00 +0000 232 JOHNNIE RAY LOOK HOMEWARD, ANGEL 6 PB655 24 7)
          item.lastPosition = 7
        case 4500: // 1957-04-19 00:00:00 +0000 231 JOHNNIE RAY LOOK HOMEWARD, ANGEL 6 PB655 20 7)
          item.lastPosition = 8
        case 4470: // 1957-04-12 00:00:00 +0000 230 JOHNNIE RAY LOOK HOMEWARD, ANGEL 6 PB655 25 8)
          item.lastPosition = 11
        case 4443: // 1957-04-05 00:00:00 +0000 229 JOHNNIE RAY LOOK HOMEWARD, ANGEL 6 PB655 32 11)
          item.lastPosition = 17
        case 4419: // 1957-03-29 00:00:00 +0000 228 JOHNNIE RAY LOOK HOMEWARD, ANGEL 6 PB655 33 17)
          item.lastPosition = 18
        case 4390: // 1957-03-22 00:00:00 +0000 227 JOHNNIE RAY LOOK HOMEWARD, ANGEL 6 PB655 48 18)
          item.lastPosition = 27
        case 4369: // 1957-03-15 00:00:00 +0000 226 JOHNNIE RAY LOOK HOMEWARD, ANGEL 6 PB655 44 27)
          item.lastPosition = 24
        case 4336: // 1957-03-08 00:00:00 +0000 225 JOHNNIE RAY LOOK HOMEWARD, ANGEL 6 PB655 47 24)
          item.lastPosition = 25
        case 4307: // 1957-03-01 00:00:00 +0000 224 JOHNNIE RAY LOOK HOMEWARD, ANGEL 6 PB655 46 25)
          item.lastPosition = 27
        case 4279: // 1957-02-22 00:00:00 +0000 223 JOHNNIE RAY LOOK HOMEWARD, ANGEL 6 PB655 15 27)
          item.lastPosition = -2

        case 270222: // 2021-03-05 00:00:00 +0000 3565 22 24 GLASS ANIMALS HEAT WAVES GBUM72000433
          item._position = 22
          item.lastPosition = 23
        
        case 270270: // 2021-03-05 00:00:00 +0000 3565 69 72 KILLERS MR BRIGHTSIDE USIR20400274
          item._position = 69
          item.lastPosition = 68

        case 137003: // 1995-09-03 00:00:00 +0000 2234 85 5 OASIS ROLL WITH IT CRESCD212
          item.lastPosition = 2
          
        case 142887: // 1996-10-13 00:00:00 +0000 2292 -2 89 PULP DISCO 2000 CID623
          item.lastPosition = -1

        case 270213: // 2021-03-05 00:00:00 +0000 3565 11 15 WEEKND SAVE YOUR TEARS USUG12000658
          item._position = 11

        case 33062: // 1969-05-21 00:00:00 +0000 862 45 13 5TH DIMENSION AQUARIUS/LET THE SUNSHINE IN LBF15193
          item.lastPosition = 23

        case 98926: // 1987-08-30 00:00:00 +0000 1816 93 30 THE CULT WILD FLOWER BEG195
          item.lastPosition = 30

        case 98826: // 1987-08-23 00:00:00 +0000 1815 24 30 THE CULT WILD FLOWER BEG195
          item.lastPosition = -2

        case 270231: // 2021-03-05 00:00:00 +0000 3565 26 33 WEEKND BLINDING LIGHTS USUG11904206
          item._position = 26
          item.lastPosition = 24

        case 270241: // 2021-03-05 00:00:00 +0000 3565 38 43 DUA LIPA LEVITATING GBAHT2000202
          item._position = 38
          item.lastPosition = 37

        case 270224: // 2021-03-05 00:00:00 +0000 3565 27 26 TOM GRENNAN LITTLE BIT OF LOVE GBARL2001197
          item._position = 27
          item.lastPosition = 32

        case 270234: // 2021-03-05 00:00:00 +0000 3565 29 36 JOEL CORRY FT MNEK HEAD & HEART UK4ZF2000305
          item._position = 29
          item.lastPosition = 26

        case 270230: // 2021-03-05 00:00:00 +0000 3565 34 32 ELLA HENDERSON & TOM GRENNAN LET'S GO HOME TOGETHER GBAHS2100002
          item._position = 34
          item.lastPosition = 28
          
        case 270253: // 2021-03-05 00:00:00 +0000 3565 47 55 TONES & I DANCE MONKEY QZES71982312
          item._position = 47
          item.lastPosition = 48

        case 270215: // 2021-03-05 00:00:00 +0000 3565 20 17 JOEL CORRY/RAYE/DAVID GUETTA BED UK4ZF2100069
          item._position = 20
          item.lastPosition = -2
        case 270205: // 2021-03-05 00:00:00 +0000 3565 5 7 RITON/NIGHTCRAWLERS/MUFASA FRIDAY GBCEN2000164
          item._position = 5
          item.lastPosition = 7
        case 270274: // 2021-03-05 00:00:00 +0000 3565 60 76 HARRY STYLES WATERMELON SUGAR USSM11912587
          item._position = 60
          item.lastPosition = 46
        case 270201: // 2021-03-05 00:00:00 +0000 3565 4 3 TIESTO THE BUSINESS USATV2003257
          item._position = 4
          item.lastPosition = 4
        case 270271: // 2021-03-05 00:00:00 +0000 3565 68 73 TOM ZANETTI DIDN'T KNOW ZZOPM2104432
          item._position = 68
          item.lastPosition = 61
        case 270228: // 2021-03-05 00:00:00 +0000 3565 32 30 MASKED WOLF ASTRONAUT IN THE OCEAN USAT22100017
          item._position = 32
          item.lastPosition = 35
        case 250299: // 2017-05-12 00:00:00 +0000 3366 4 1 LUIS FONSI/DADDY YANKEE/BIEBER DESPACITO (REMIX) USUM71703825
          item.lastPosition = -2
        case 216098: // 2010-10-17 00:00:00 +0000 3023 83 100 LIL WAYNE FT NICKI MINAJ WHAT'S WRONG WITH THEM MIUCT6276
          item.lastPosition = -2

        case 207649: // 2009-03-08 00:00:00 +0000 2939 59 51 ENRIQUE IGLESIAS FT CIARA TAKIN BACK MY LOVE MIUCT4559
          item._chartTitle = "TAKIN' BACK MY LOVE"
        case 207557: // 2009-03-01 00:00:00 +0000 2938 88 59 ENRIQUE IGLESIAS FT CIARA TAKIN BACK MY LOVE MIUCT4559
          item._chartTitle = "TAKIN' BACK MY LOVE"

        case 201842: // 2008-01-27 00:00:00 +0000 2881 78 44 MICHAEL JACKSON FT WILL I AM THE GIRL IS MINE CATCO133457194
          item._chartTitle = "THE GIRL IS MINE 2008"
        case 201776: // 2008-01-20 00:00:00 +0000 2880 -2 78 MICHAEL JACKSON FT WILL I AM THE GIRL IS MINE CATCO133457194
          item._chartTitle = "THE GIRL IS MINE 2008"

        case 300392: // 2000-01-02 00:00:00 +0000 2460 121 96 FRAGMA TOCA ME CDTIV120
          item.lastPosition = -1
        
        case 300396: // 2000-01-02 00:00:00 +0000 2460 105 100 BINARY FINARY 1999 CDTIV118
          item.lastPosition = -1

        case 300383: // 2000-01-02 00:00:00 +0000 2460 144 87 MARTINE MCCUTCHEON PERFECT MOMENT SINCD7
          item.lastPosition = -1

        case 300385: // 2000-01-02 00:00:00 +0000 2460 129 89 EMBRACE HOOLIGAN HUTCD123
          item.lastPosition = -1

        case 300388: // 2000-01-02 00:00:00 +0000 2460 110 92 ALICE DEEJAY BETTER OFF ALONE CDTIV113
          item.lastPosition = -1

        case 300395: // 2000-01-02 00:00:00 +0000 2460 112 99 BECK SEXX LAWS 4971812
          item.lastPosition = -1

        case 300394: // 2000-01-02 00:00:00 +0000 2460 131 98 YORK THE AWAKENING FESCD60
          item.lastPosition = -1

        case 300382: // 2000-01-02 00:00:00 +0000 2460 109 86 ATB 9PM (TILL I COME) MOSCDS132
          item.lastPosition = -1

        case 300391: // 2000-01-02 00:00:00 +0000 2460 118 95 PULP DISCO 2000 CID623
          item.lastPosition = -1

        case 135941: // 1995-06-18 00:00:00 +0000 2223 5 43 MICHAEL JACKSON/JANET JACKSON SCREAM 6621277
          item.lastPosition = -2

        case 136055: // 1995-06-25 00:00:00 +0000 2224 47 57 MICHAEL JACKSON/JANET JACKSON SCREAM 6621277
          item.lastPosition = 43

        case 136006: // 1995-06-25 00:00:00 +0000 2224 47 8 MICHAEL JACKSON/JANET JACKSON SCREAM 6620222
          item.lastPosition = 4

        case 136117: // 1995-07-02 00:00:00 +0000 2225 65 19 MICHAEL JACKSON/JANET JACKSON SCREAM 6620222
          item.lastPosition = 8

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
    /*
    print("-----------------------")
    for week in history.chartWeeks.reversed() {
      for item in week.chartItems {
        if item.catalogueNumber == "7N17706" { // }|| item.catalogueNumber == "TMG696" {
          print("\(item.occChartEntryId) \(item.chartDate) \(item.chartNumber) \(item.lastPosition!) \(item.position) \(item.chartArtist) \(item.chartTitle) \(item.catalogueNumber!)")
        }
      }
    }
    */
    print("done")
    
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
      readFile(path: url.path(), showAlert: true)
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
