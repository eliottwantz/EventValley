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
  var selectedArtist: Artist?
  var isLoading = false
  var error: NetworkError?

  private let apiService: APIServiceProtocol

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
      self.artists = []
    }
  }

}
