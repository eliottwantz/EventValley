//
//  ModelTests.swift
//  EventValleyTests
//
//  Created by Eliott on 2025-09-11.
//

import Testing

@testable import EventValley

@Suite struct ModelTests {

  @Test func artistImageURL_encodesSpaces() {
    let artist = Artist(id: 1, name: "AC DC", genre: "Rock")
    #expect(artist.imageUrl.absoluteString == "https://songleap.s3.amazonaws.com/artists/AC%20DC.png")
  }

  @Test func artistImageURL_encodesSpecialCharacters() {
    let artist = Artist(id: 2, name: "Guns N' Roses", genre: "Rock")
    #expect(artist.imageUrl.absoluteString == "https://songleap.s3.amazonaws.com/artists/Guns%20N'%20Roses.png")
  }

  @Test func artistImageURL_encodesAmpersand() {
    let artist = Artist(id: 3, name: "Me & You", genre: "Pop")
    #expect(artist.imageUrl.absoluteString == "https://songleap.s3.amazonaws.com/artists/Me%20&%20You.png")
  }

  @Test func venueImageURL_encodesSpaces() {
    let venue = Venue(id: 1, name: "Madison Square", sortId: 1)
    #expect(venue.imageUrl.absoluteString == "https://songleap.s3.amazonaws.com/venues/Madison%20Square.png")
  }

  @Test func venueImageURL_encodesSpecialCharacters() {
    let venue = Venue(id: 2, name: "O'Malley's Pub", sortId: 2)
    #expect(venue.imageUrl.absoluteString == "https://songleap.s3.amazonaws.com/venues/O'Malley's%20Pub.png")
  }

  @Test func venueImageURL_encodesAmpersand() {
    let venue = Venue(id: 3, name: "Rock & Roll Hall", sortId: 3)
    #expect(venue.imageUrl.absoluteString == "https://songleap.s3.amazonaws.com/venues/Rock%20&%20Roll%20Hall.png")
  }
}
