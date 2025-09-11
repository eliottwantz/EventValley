//
//  Venue.swift
//  EventValley
//
//  Created by Eliott on 2025-09-10.
//

import Foundation

struct Venue: Codable, Identifiable, Hashable {
  let id: Int
  let name: String
  let sortId: Int
  var imageUrl: URL {
    let encodedName = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? name
    return URL(string: "https://songleap.s3.amazonaws.com/venues/\(encodedName).png")!
  }
}
