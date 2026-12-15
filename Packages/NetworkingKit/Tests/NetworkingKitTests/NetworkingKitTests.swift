import XCTest
@testable import NetworkingKit

final class NetworkingKitTests: XCTestCase {
    
    func test_Invalid_Url() async throws {
        let sut = MockApiClient.getDummyApiClient()
        var components = URLComponents()
           components.scheme = "https"
           components.host = "anyURL.com"
           components.path = "v1/forecast"
        do{
           _ = try await sut.getResults(from: components)
            XCTFail("Error! , expected invalidURL")
        } catch let error as NetworkError {
            XCTAssert(error == .invalidURL, "invalid URL fired correctly")
        }catch {
            XCTFail("expected invalidURL but got a different error \(error) ")
        }
    }
    
    func test_URL_isCalled_Once() async throws {
        let sut = MockUrlSession.success(statusCode: 200, data: Self.correctResponse())
        let apiClient = MockApiClient.getDummyApiClient(mockURLSession: sut)
        var components = URLComponents()
           components.scheme = "https"
           components.host = "anyURL.com"
           components.path = "/v1/forecast"
        do{
            _ = try await apiClient.getResults(from: components)
            XCTAssertEqual(sut.urls.count, 1, "URL should be called once")
            
        } catch {
            XCTFail("expected to not get an error")
        }
    }

    func test_incorrectStatusCode() async throws {
        let sut = MockUrlSession.success(statusCode: 404, data: Self.correctResponse())
        let apiClient = MockApiClient.getDummyApiClient(mockURLSession: sut)
        var components = URLComponents()
        components.scheme = "https"
        components.host = "anyURL.com"
        components.path = "/v1/forecast"
        do {
            _ = try await apiClient.getResults(from: components)
            XCTFail("Error! , expected badResponse")
        } catch let error as NetworkError {
            XCTAssert(error == .badResponse, "badResponse fired correctly")
        } catch {
            XCTFail("expected badResponse but got a different error \(error)")
        }
    }
    
    func test_Correct_Response() async throws {
        let mockURLSession = MockUrlSession.success(statusCode: 200, data: Self.correctResponse())
        let apiClient = MockApiClient.getDummyApiClient(mockURLSession: mockURLSession)
        var components = URLComponents()
        components.scheme = "https"
        components.host = "anyURL.com"
        components.path = "/v1/forecast"
        do {
            let arr : [DummyModel] = try await apiClient.getResults(from: components)
            XCTAssertEqual(arr.count, 1, "Expected 1 object in the array")
            XCTAssertEqual(arr[0].id, 1, "Expected id to be 1")
            XCTAssertEqual(arr[0].name, "Any Name", "Expected name to be 'Any Name'")
        } catch {
            XCTFail("this error is not expected \(error)")
        }
    }
    
    func test_Incorrect_Response() async throws {
        let mockURLSession = MockUrlSession.success(statusCode: 200, data: Self.incorrectResponse())
        let apiClient = MockApiClient.getDummyApiClient(mockURLSession: mockURLSession)
        var components = URLComponents()
        components.scheme = "https"
        components.host = "anyURL.com"
        components.path = "/v1/forecast"
        do {
            let _ = try await apiClient.getResults(from: components)
            XCTFail("should throw error")
        } catch let error as NetworkError {
            XCTAssert(error == .decodingError, "decodingError fired correctly")
        }
    }
    
  
}

extension NetworkingKitTests {
    static func correctResponse() -> Data {
        let correctResponse = """
            [
            {
            "id" : 1,
            "name" : "Any Name"
            }
            ]
            """.data(using: .utf8)!
        return correctResponse
    }
    
    static func incorrectResponse() -> Data {
        let correctResponse = """
            {
            id : 1,
            name : "Any Name"
            }
            """.data(using: .utf8)!
        return correctResponse
    }
            
}
