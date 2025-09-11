//
//  VenueViewModel.swift
//  EventValley
//
//  Created by Eliott on 2025-09-10.
//

import Foundation
import SwiftUI

@Observable
class VenueViewModel {
  var venues = [Venue]()
  var venuePerformances = [VenuePerformance]()
  var selectedVenue: Venue?
  var searchText = ""

  var hasDoneInitialFetch = false
  var isLoading = false
  var isLoadingPerformances = false
  var error: NetworkError?
  var performanceNetworkError: NetworkError?

  private let apiService: APIServiceProtocol

  var filteredVenues: [Venue] {
    if searchText.isEmpty {
      return venues
    } else {
      return venues.filter { venue in
        venue.name.localizedCaseInsensitiveContains(searchText)
      }
    }
  }

  init(apiService: APIServiceProtocol = APIService()) {
    self.apiService = apiService
  }

  @MainActor
  func fetchVenues() async {
    print("Fetching VENUES...")
    isLoading = true
    defer { isLoading = false }

    let result = await apiService.fetchVenues()

    switch result {
    case .success(let venues):
      self.venues = venues.sorted { $0.sortId < $1.sortId }
      self.error = nil
    case .failure(let error):
      print("VenueViewModel.fetchVenues error: \(error)")
      guard !error.isCancelledError else { return }
      self.error = error
      hasDoneInitialFetch = true
    }
  }

  @MainActor
  func fetchVenuePerformances(venueId: Int, dateRange: DateRange) async {
    isLoadingPerformances = true
    defer { isLoadingPerformances = false }

    let result = await apiService.fetchVenuePerformances(venueId: venueId, dateRange: dateRange)

    switch result {
    case .success(let performances):
      self.venuePerformances = performances.sorted { $0.date < $1.date }
      self.performanceNetworkError = nil
    case .failure(let error):
      print("VenueViewModel.fetchVenuePerformances error: \(error)")
      self.performanceNetworkError = error
    }
  }

}
