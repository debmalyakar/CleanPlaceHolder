// The Swift Programming Language
// https://docs.swift.org/swift-book
import Foundation

// Error scopes for network failures
public enum NetworkError: Error, Equatable {
    case invalidURL
    case badResponse
    case decodingError
    case emptyData
}

public protocol APIClient<T> {
    associatedtype T : Decodable
    var urlSession : URLSessionProtocol { get }
    func getResults(from urlComponent : URLComponents) async throws -> T
    nonisolated func decode(data: Data) async throws -> T
}

public protocol URLSessionProtocol {
    func data(
        from url: URL,
        delegate: (any URLSessionTaskDelegate)?
    ) async throws -> (Data, URLResponse)
}

extension URLSession : URLSessionProtocol { }

extension APIClient {
    func getResults(from urlComponent : URLComponents) async throws -> T {
        guard let url = urlComponent.url else {
            throw NetworkError.invalidURL
        }
        let (data , response) = try await urlSession.data(from : url, delegate: nil)
        // Validate HTTP response status
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.badResponse
        }
        do {
            let response : T = try await decode(data: data)
            return response
        }catch {
            throw NetworkError.decodingError
        }
    }
    
    nonisolated func decode(data: Data) async throws -> T {
        try JSONDecoder().decode(T.self, from: data)
    }

}

