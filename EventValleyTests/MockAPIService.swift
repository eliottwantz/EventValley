//
//  MockAPIService.swift
//  EventValleyTests
//
//  Created by Eliott on 2025-09-11.
//

import Foundation

@testable import EventValley

final class MockAPIService: APIServiceProtocol {
  var artistsResult: Result<[Artist], NetworkError> = .success([])
  var artistResultById: [Int: Result<Artist, NetworkError>] = [:]
  var artistPerformancesResult: Result<[ArtistPerformance], NetworkError> = .success([])
  var venuesResult: Result<[Venue], NetworkError> = .success([])
  var venueResultById: [Int: Result<Venue, NetworkError>] = [:]
  var venuePerformancesResult: Result<[VenuePerformance], NetworkError> = .success([])

  func fetchArtists() async -> Result<[Artist], NetworkError> {
    return artistsResult
  }

  func fetchArtist(byId id: Int) async -> Result<Artist, NetworkError> {
    return artistResultById[id] ?? .failure(.noData)
  }

  func fetchArtistPerformances(artistId id: Int, dateRange: DateRange) async -> Result<
    [ArtistPerformance], NetworkError
  > {
    return artistPerformancesResult
  }

  func fetchVenues() async -> Result<[Venue], NetworkError> {
    return venuesResult
  }

  func fetchVenue(byId id: Int) async -> Result<Venue, NetworkError> {
    return venueResultById[id] ?? .failure(.noData)
  }

  func fetchVenuePerformances(venueId id: Int, dateRange: DateRange) async -> Result<[VenuePerformance], NetworkError> {
    return venuePerformancesResult
  }
}
