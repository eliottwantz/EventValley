import Foundation

extension NetworkError {
  var uiError: String {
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
    }
  }
}
