// -----------------------------------------------------------------------------
// Normalize.swift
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
//     17/12/2026  Paul Willmott - Normalize.swift created
// -----------------------------------------------------------------------------

import Foundation

public func normalizeArtistName(name:String) -> String {
  
  var temp = name.lowercased().trimmingCharacters(in: .whitespaces)
  
  // Remove leading "the", except for "the the"
  
  if temp != "the the" && temp.prefix(4) == "the " {
    temp = String(temp.suffix(temp.count - 4))
  }
  
  // Replace the "!" in "p!nk"
  
  temp = temp.replacingOccurrences(of: "p!nk", with: "pink")
  
  // remove illegal characters
  
  let notAllowed : Set<Character> = ["(", ")","\'", "*", ".", "!", ","]
  
  for char in notAllowed {
    temp = temp.replacingOccurrences(of: "\(char)", with: "")
  }
  
  // replace spaces and "/" with dashes
  
  temp = temp.replacingOccurrences(of: " ", with: "-")
  temp = temp.replacingOccurrences(of: "/", with: "-")

  // replace "&" with "and"
  
  temp = temp.replacingOccurrences(of: "&", with: "and")
  
  // Replace featurings with FT
  
  let ft = ["-featuring-", "-feat-", "-with-"]
  
  for option in ft {
    temp = temp.replacingOccurrences(of: option, with: "-ft-")
  }

  // Remove parentheticals
  
  let pTypes : [(Character,Character)] = [("(",")"), ("{","}"), ("[","]")]
  
  for p in pTypes {
    
    var temp2 = ""
    var inParenthesis = false
    
    for c in temp {
      if c == p.0 {
        inParenthesis = true
      }
      else if c == p.1 {
        inParenthesis = false
      }
      else if !inParenthesis {
        temp2 += String(c)
      }
    }
    
    temp = temp2
    
  }
  
  // Single space
  
  temp = temp.replacingOccurrences(of: "--", with: "-")
  
  return temp

}
