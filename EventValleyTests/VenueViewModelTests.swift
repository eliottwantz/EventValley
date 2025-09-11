//
//  VenueViewModelTests.swift
//  EventValleyTests
//
//  Created by Eliott on 2025-09-11.
//

import Foundation
import Testing

@testable import EventValley

@Suite struct VenueViewModelTests {

  @Test func fetchVenues_sortsBySortId() async {
    let mock = MockAPIService()
    mock.venuesResult = .success([
      Venue(id: 2, name: "Venue B", sortId: 3),
      Venue(id: 1, name: "Venue A", sortId: 1),
      Venue(id: 3, name: "Venue C", sortId: 2),
    ])

    let viewModel = VenueViewModel(apiService: mock)
    await viewModel.fetchVenues()

    #expect(viewModel.venues.map(\.sortId) == [1, 2, 3])
    #expect(viewModel.venues.map(\.name) == ["Venue A", "Venue C", "Venue B"])
    #expect(viewModel.error == nil)
    #expect(viewModel.isLoading == false)
  }

  @Test func fetchVenues_setsErrorOnFailure() async {
    let mock = MockAPIService()
    mock.venuesResult = .failure(.invalidURL)

    let viewModel = VenueViewModel(apiService: mock)
    await viewModel.fetchVenues()

    #expect(viewModel.venues.isEmpty)
    #expect(viewModel.error != nil)
    #expect(viewModel.isLoading == false)
  }

  @Test func fetchVenues_clearsErrorOnSuccess() async {
    let mock = MockAPIService()
    let viewModel = VenueViewModel(apiService: mock)

    mock.venuesResult = .failure(.noData)
    await viewModel.fetchVenues()
    #expect(viewModel.error != nil)

    mock.venuesResult = .success([Venue(id: 1, name: "Test Venue", sortId: 1)])
    await viewModel.fetchVenues()

    #expect(viewModel.error == nil)
    #expect(viewModel.venues.count == 1)
  }

  @Test func fetchVenuePerformances_sortsByDate() async {
    let now = Date()
    let later = now.addingTimeInterval(7200)
    let artist = Artist(id: 1, name: "Test Artist", genre: "Rock")

    let mock = MockAPIService()
    mock.venuePerformancesResult = .success([
      VenuePerformance(id: 2, artist: artist, venueId: 1, date: later),
      VenuePerformance(id: 1, artist: artist, venueId: 1, date: now),
    ])

    let viewModel = VenueViewModel(apiService: mock)
    let dateRange = DateRange(from: now, to: later)
    await viewModel.fetchVenuePerformances(venueId: 1, dateRange: dateRange)

    #expect(viewModel.venuePerformances.map(\.id) == [1, 2])
    #expect(viewModel.performanceNetworkError == nil)
    #expect(viewModel.isLoadingPerformances == false)
  }

  @Test func fetchVenuePerformances_setsErrorOnFailure() async {
    let mock = MockAPIService()
    mock.venuePerformancesResult = .failure(.invalidResponse)

    let viewModel = VenueViewModel(apiService: mock)
    let dateRange = DateRange(from: Date(), to: Date())
    await viewModel.fetchVenuePerformances(venueId: 1, dateRange: dateRange)

    #expect(viewModel.venuePerformances.isEmpty)
    #expect(viewModel.performanceNetworkError != nil)
    #expect(viewModel.isLoadingPerformances == false)
  }

  @Test func fetchVenuePerformances_clearsErrorOnSuccess() async {
    let mock = MockAPIService()
    let viewModel = VenueViewModel(apiService: mock)
    let dateRange = DateRange(from: Date(), to: Date())

    mock.venuePerformancesResult = .failure(.networkError(MockNetworkError.connectionFailed))
    await viewModel.fetchVenuePerformances(venueId: 1, dateRange: dateRange)
    #expect(viewModel.performanceNetworkError != nil)

    let artist = Artist(id: 1, name: "Test Artist", genre: "Pop")
    mock.venuePerformancesResult = .success([
      VenuePerformance(id: 1, artist: artist, venueId: 1, date: Date())
    ])
    await viewModel.fetchVenuePerformances(venueId: 1, dateRange: dateRange)

    #expect(viewModel.performanceNetworkError == nil)
    #expect(viewModel.venuePerformances.count == 1)
  }
}
