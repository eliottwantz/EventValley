//
//  EventValleyTests.swift
//  EventValleyTests
//
//  Created by Eliott on 2025-09-10.
//

import Foundation
import Testing

@testable import EventValley

@Suite struct PerformanceSortingTests {

  @Test func artistPerformances_sortByDateAscending() async {
    let baseDate = Date()
    let date1 = baseDate
    let date2 = baseDate.addingTimeInterval(3600)
    let date3 = baseDate.addingTimeInterval(7200)

    let venue = Venue(id: 1, name: "Test Venue", sortId: 1)

    let unsortedPerformances = [
      ArtistPerformance(id: 2, artistId: 1, venue: venue, date: date2),
      ArtistPerformance(id: 3, artistId: 1, venue: venue, date: date3),
      ArtistPerformance(id: 1, artistId: 1, venue: venue, date: date1),
    ]

    let mock = MockAPIService()
    mock.artistPerformancesResult = .success(unsortedPerformances)

    let viewModel = ArtistViewModel(apiService: mock)
    let dateRange = DateRange(from: date1, to: date3)
    await viewModel.fetchArtistPerformances(artistId: 1, dateRange: dateRange)

    #expect(viewModel.artistPerformances.map(\.id) == [1, 2, 3])

    let sortedDates = viewModel.artistPerformances.map(\.date)
    #expect(sortedDates == [date1, date2, date3])
  }

  @Test func venuePerformances_sortByDateAscending() async {
    let baseDate = Date()
    let date1 = baseDate
    let date2 = baseDate.addingTimeInterval(1800)
    let date3 = baseDate.addingTimeInterval(3600)

    let artist = Artist(id: 1, name: "Test Artist", genre: "Rock")

    let unsortedPerformances = [
      VenuePerformance(id: 3, artist: artist, venueId: 1, date: date3),
      VenuePerformance(id: 1, artist: artist, venueId: 1, date: date1),
      VenuePerformance(id: 2, artist: artist, venueId: 1, date: date2),
    ]

    let mock = MockAPIService()
    mock.venuePerformancesResult = .success(unsortedPerformances)

    let viewModel = VenueViewModel(apiService: mock)
    let dateRange = DateRange(from: date1, to: date3)
    await viewModel.fetchVenuePerformances(venueId: 1, dateRange: dateRange)

    #expect(viewModel.venuePerformances.map(\.id) == [1, 2, 3])

    let sortedDates = viewModel.venuePerformances.map(\.date)
    #expect(sortedDates == [date1, date2, date3])
  }

  @Test func emptyPerformanceArrays_remainEmpty() async {
    let mock = MockAPIService()
    mock.artistPerformancesResult = .success([])
    mock.venuePerformancesResult = .success([])

    let artistViewModel = ArtistViewModel(apiService: mock)
    let venueViewModel = VenueViewModel(apiService: mock)

    let dateRange = DateRange(from: Date(), to: Date())

    await artistViewModel.fetchArtistPerformances(artistId: 1, dateRange: dateRange)
    await venueViewModel.fetchVenuePerformances(venueId: 1, dateRange: dateRange)

    #expect(artistViewModel.artistPerformances.isEmpty)
    #expect(venueViewModel.venuePerformances.isEmpty)
  }
}
