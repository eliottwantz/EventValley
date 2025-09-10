//
//  Performance.swift
//  EventValley
//
//  Created by Eliott on 2025-09-10.
//

import Foundation

struct Performance: Codable, Identifiable {
  let id: Int
  let artistId: Int
  let venueId: Int
  let date: Date
}
