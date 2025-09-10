//
//  Artist.swift
//  EventValley
//
//  Created by Eliott on 2025-09-10.
//

import Foundation

struct Artist: Codable, Identifiable, Hashable {
  let id: Int
  let name: String
  let genre: String
  var imageUrl: URL {
    let encodedName = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? name
    return URL(string: "https://songleap.s3.amazonaws.com/artists/\(encodedName).png")!
  }
}
