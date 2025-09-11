//
//  ArtistViewModelTests.swift
//  EventValleyTests
//
//  Created by Eliott on 2025-09-11.
//

import Foundation
import Testing

@testable import EventValley

@Suite struct ArtistViewModelTests {

  @Test func fetchArtists_sortsByName() async {
    let mock = MockAPIService()
    mock.artistsResult = .success([
      Artist(id: 2, name: "Charlie", genre: "Rock"),
      Artist(id: 1, name: "Alpha", genre: "Pop"),
      Artist(id: 3, name: "Beta", genre: "Jazz"),
    ])

    let viewModel = ArtistViewModel(apiService: mock)
    await viewModel.fetchArtists()

    #expect(viewModel.artists.map(\.name) == ["Alpha", "Beta", "Charlie"])
    #expect(viewModel.error == nil)
    #expect(viewModel.isLoading == false)
  }

  @Test func fetchArtists_setsErrorOnFailure() async {
    let mock = MockAPIService()
    mock.artistsResult = .failure(.invalidResponse)

    let viewModel = ArtistViewModel(apiService: mock)
    await viewModel.fetchArtists()

    #expect(viewModel.artists.isEmpty)
    #expect(viewModel.error != nil)
    #expect(viewModel.isLoading == false)
  }

  @Test func fetchArtists_clearsErrorOnSuccess() async {
    let mock = MockAPIService()
    let viewModel = ArtistViewModel(apiService: mock)

    mock.artistsResult = .failure(.noData)
    await viewModel.fetchArtists()
    #expect(viewModel.error != nil)

    mock.artistsResult = .success([Artist(id: 1, name: "Test", genre: "Pop")])
    await viewModel.fetchArtists()

    #expect(viewModel.error == nil)
    #expect(viewModel.artists.count == 1)
  }

  @Test func fetchArtistPerformances_sortsByDate() async {
    let now = Date()
    let later = now.addingTimeInterval(3600)
    let venue = Venue(id: 1, name: "Main Hall", sortId: 1)

    let mock = MockAPIService()
    mock.artistPerformancesResult = .success([
      ArtistPerformance(id: 2, artistId: 1, venue: venue, date: later),
      ArtistPerformance(id: 1, artistId: 1, venue: venue, date: now),
    ])

    let viewModel = ArtistViewModel(apiService: mock)
    let dateRange = DateRange(from: now, to: later)
    await viewModel.fetchArtistPerformances(artistId: 1, dateRange: dateRange)

    #expect(viewModel.artistPerformances.map(\.id) == [1, 2])
    #expect(viewModel.performanceNetworkError == nil)
    #expect(viewModel.isLoadingPerformances == false)
  }

  @Test func fetchArtistPerformances_setsErrorOnFailure() async {
    let mock = MockAPIService()
    mock.artistPerformancesResult = .failure(.decodingError(MockDecodingError.invalidFormat))

    let viewModel = ArtistViewModel(apiService: mock)
    let dateRange = DateRange(from: Date(), to: Date())
    await viewModel.fetchArtistPerformances(artistId: 1, dateRange: dateRange)

    #expect(viewModel.artistPerformances.isEmpty)
    #expect(viewModel.performanceNetworkError != nil)
    #expect(viewModel.isLoadingPerformances == false)
  }

  @Test func fetchArtistPerformances_clearsErrorOnSuccess() async {
    let mock = MockAPIService()
    let viewModel = ArtistViewModel(apiService: mock)
    let dateRange = DateRange(from: Date(), to: Date())

    mock.artistPerformancesResult = .failure(.networkError(MockNetworkError.connectionFailed))
    await viewModel.fetchArtistPerformances(artistId: 1, dateRange: dateRange)
    #expect(viewModel.performanceNetworkError != nil)

    let venue = Venue(id: 1, name: "Test Venue", sortId: 1)
    mock.artistPerformancesResult = .success([
      ArtistPerformance(id: 1, artistId: 1, venue: venue, date: Date())
    ])
    await viewModel.fetchArtistPerformances(artistId: 1, dateRange: dateRange)

    #expect(viewModel.performanceNetworkError == nil)
    #expect(viewModel.artistPerformances.count == 1)
  }
}

enum MockDecodingError: Error {
  case invalidFormat
}

enum MockNetworkError: Error {
  case connectionFailed
}
