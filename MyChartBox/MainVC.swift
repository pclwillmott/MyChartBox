//
//  MainVC.swift
//  MyChartBox
//
//  Created by Paul Willmott on 05/07/2020.
//  Copyright © 2020 Paul Willmott. All rights reserved.
//

import Cocoa
import AVFoundation

enum PlayerState {
  case Start
  case PlayingShow
  case Stop
}

public var musicLibrary = Music()!
