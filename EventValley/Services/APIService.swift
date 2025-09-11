//
//  APIService.swift
//  EventValley
//
//  Created by Eliott on 2025-09-10.
//

import Foundation
import SwiftUI

protocol APIServiceProtocol {
  func fetchArtists() async -> Result<[Artist], NetworkError>
  func fetchArtist(byId id: Int) async -> Result<Artist, NetworkError>
  func fetchArtistPerformances(artistId id: Int, dateRange: DateRange) async -> Result<
    [ArtistPerformance], NetworkError
  >
  func fetchVenues() async -> Result<[Venue], NetworkError>
  func fetchVenue(byId id: Int) async -> Result<Venue, NetworkError>
  func fetchVenuePerformances(venueId id: Int, dateRange: DateRange) async -> Result<
    [VenuePerformance], NetworkError
  >
}

enum NetworkError: Error {
  case invalidURL
  case invalidResponse
  case noData
  case decodingError(Error)
  case networkError(Error)
  case timeout
}

class APIService: APIServiceProtocol {
  // MARK: - Private properties

  private let baseURL = "https://api.leapmobileinterview.com"
  private let session: URLSession = {
    let config = URLSessionConfiguration.default
    config.timeoutIntervalForRequest = 10.0
    config.timeoutIntervalForResource = 10.0
    return URLSession(configuration: config)
  }()

  private let dateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    return formatter
  }()

  private let queryDateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd"
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    return formatter
  }()

  // MARK: - Private Helpers

  private func fetch<T: Decodable>(
    _ endpoint: String, dateRange: DateRange? = nil
  ) async -> Result<T, NetworkError> {
    guard var components = URLComponents(string: "\(baseURL)\(endpoint)") else {
      return .failure(.invalidURL)
    }
    if let dateRange = dateRange {
      components.queryItems = [
        URLQueryItem(name: "from", value: queryDateFormatter.string(from: dateRange.from)),
        URLQueryItem(name: "to", value: queryDateFormatter.string(from: dateRange.to)),
      ]
    }

    guard let url = components.url else {
      return .failure(.invalidURL)
    }

    do {
      let (data, response) = try await session.data(from: url)
      guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
        return .failure(.invalidResponse)
      }

      guard !data.isEmpty else {
        return .failure(.noData)
      }

      let decoder = JSONDecoder()
      decoder.dateDecodingStrategy = .formatted(dateFormatter)
      let decoded = try decoder.decode(T.self, from: data)
      return .success(decoded)
    } catch let decodingError as DecodingError {
      return .failure(.decodingError(decodingError))
    } catch {
      if (error as NSError).code == NSURLErrorTimedOut {
        return .failure(.timeout)
      }
      return .failure(.networkError(error))
    }
  }

  // MARK: - Artists

  func fetchArtists() async -> Result<[Artist], NetworkError> {
    return await fetch("/artists")
  }

  func fetchArtist(byId id: Int) async -> Result<Artist, NetworkError> {
    return await fetch("/artists/\(id)")
  }

  func fetchArtistPerformances(artistId id: Int, dateRange: DateRange) async -> Result<
    [ArtistPerformance], NetworkError
  > {
    return await fetch("/artists/\(id)/performances", dateRange: dateRange)
  }

  // MARK: - Venues

  func fetchVenues() async -> Result<[Venue], NetworkError> {
    return await fetch("/venues")
  }

  func fetchVenue(byId id: Int) async -> Result<Venue, NetworkError> {
    return await fetch("/venues/\(id)")
  }

  func fetchVenuePerformances(venueId id: Int, dateRange: DateRange) async -> Result<
    [VenuePerformance], NetworkError
  > {
    return await fetch("/venues/\(id)/performances", dateRange: dateRange)
  }

}
