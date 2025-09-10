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

struct ArtistPerformance: Codable, Identifiable {
  let id: Int
  let artistId: Int
  let venue: Venue
  let date: Date
}

struct VenuePerformance: Codable, Identifiable {
  let id: Int
  let artist: Artist
  let venueId: Int
  let date: Date
}
