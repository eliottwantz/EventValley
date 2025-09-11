//
//  ArtistViewModel.swift
//  EventValley
//
//  Created by Eliott on 2025-09-10.
//

import Foundation
import SwiftUI

@Observable
class ArtistViewModel {
  var artists = [Artist]()
  var artistPerformances = [ArtistPerformance]()
  var selectedArtist: Artist?
  var searchText = ""

  var isLoading = false
  var isLoadingPerformances = false
  var error: NetworkError?
  var performanceNetworkError: NetworkError?

  private let apiService: APIServiceProtocol

  var filteredArtists: [Artist] {
    if searchText.isEmpty {
      return artists
    } else {
      return artists.filter { artist in
        artist.name.localizedCaseInsensitiveContains(searchText)
          || artist.genre.localizedCaseInsensitiveContains(searchText)
      }
    }
  }

  init(apiService: APIServiceProtocol = APIService()) {
    self.apiService = apiService
  }

  @MainActor
  func fetchArtists() async {
    isLoading = true
    defer { isLoading = false }

    let result = await apiService.fetchArtists()

    switch result {
    case .success(let artists):
      self.artists = artists.sorted { $0.name < $1.name }
      self.error = nil
    case .failure(let error):
      print("ArtistViewModel.fetchArtists error: \(error)")
      self.error = error
    }
  }

  @MainActor
  func fetchArtistPerformances(artistId: Int, dateRange: DateRange) async {
    isLoadingPerformances = true
    defer { isLoadingPerformances = false }

    let result = await apiService.fetchArtistPerformances(artistId: artistId, dateRange: dateRange)

    switch result {
    case .success(let performances):
      self.artistPerformances = performances.sorted { $0.date < $1.date }
      self.performanceNetworkError = nil
    case .failure(let error):
      print("ArtistViewModel.fetchArtistPerformances error: \(error)")
      self.performanceNetworkError = error
    }
  }

}
