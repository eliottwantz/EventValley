//
//  ImageLoader.swift
//  EventValley
//
//  Created by Eliott on 2025-09-11.
//

import Foundation
import UIKit

actor ImageLoader {
  static let shared = ImageLoader()

  private let urlSession: URLSession

  private init() {
    let configuration = URLSessionConfiguration.default

    let urlCache = URLCache(
      memoryCapacity: 20 * 1024 * 1024,  // 20MB memory
      diskCapacity: 500 * 1024 * 1024,  // 500MB disk
      diskPath: "ImageCache"
    )
    configuration.urlCache = urlCache
    configuration.requestCachePolicy = .useProtocolCachePolicy
    configuration.timeoutIntervalForRequest = 10.0
    configuration.timeoutIntervalForResource = 10.0

    let cacheDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
    print("Cache directory: \(cacheDirectory)")

    self.urlSession = URLSession(configuration: configuration)
  }

  func load(_ url: URL) async throws -> UIImage {
    let request = URLRequest(url: url)

    let (data, response) = try await urlSession.data(for: request)

    guard let httpResponse = response as? HTTPURLResponse,
      httpResponse.statusCode == 200 || httpResponse.statusCode == 304
    else {
      throw ImageLoaderError.invalidResponse
    }

    guard let image = UIImage(data: data) else {
      throw ImageLoaderError.invalidImageData
    }

    return image
  }

  func clearAll() async {
    urlSession.configuration.urlCache?.removeAllCachedResponses()
  }

  func remove(for url: URL) async {
    let request = URLRequest(url: url)
    urlSession.configuration.urlCache?.removeCachedResponse(for: request)
  }
}

enum ImageLoaderError: Error, LocalizedError {
  case invalidResponse
  case invalidImageData

  var errorDescription: String? {
    switch self {
    case .invalidResponse:
      return "Invalid server response"
    case .invalidImageData:
      return "Unable to create image from data"
    }
  }
}
