import Foundation

extension NetworkError {
  var uiError: LocalizedStringResource {
    switch self {
    case .invalidURL:
      return "Invalid URL"
    case .invalidResponse:
      return "Invalid server response"
    case .noData:
      return "The server did not return any data"
    case .decodingError(let error):
      return "Failed to decode data: \(error.localizedDescription)"
    case .networkError(let error):
      return "Network connection error: \(error.localizedDescription)"
    case .timeout:
      return "Request timed out. Server might be down. Try again later."
    }
  }

  var isCancelledError: Bool {
    switch self {
    case .networkError(let error):
      let nsError = error as NSError
      return nsError.domain == NSURLErrorDomain && nsError.code == NSURLErrorCancelled
    default:
      return false
    }
  }
}
