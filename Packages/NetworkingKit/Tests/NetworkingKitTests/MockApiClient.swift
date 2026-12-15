//
//  MockApiClient.swift
//  NetworkingKit
//
//  Created by debmalyakar on 15/12/26.
//

import Foundation
@testable import NetworkingKit

class MockApiClient : APIClient {
    
    typealias T = [DummyModel]
    
    let urlSession: any URLSessionProtocol
    
    init(urlSession: any URLSessionProtocol) {
        self.urlSession = urlSession
    }
    
}

// Helper methods
extension MockApiClient {
    static func success(url : URL , statusCode : Int , data : Data)-> MockApiClient{
        let mockUrlSession = MockUrlSession.success(statusCode: statusCode, data: data)
        return MockApiClient(urlSession: mockUrlSession)
    }
    
    static func failure(error : Error)-> MockApiClient{
        let mockUrlSession = MockUrlSession.failure(error: error)
        return MockApiClient(urlSession: mockUrlSession)
    }
    
    static func getDummyApiClient(mockURLSession : URLSessionProtocol = MockUrlSession.getDummyUrlSession()) -> MockApiClient {
        return MockApiClient(urlSession: mockURLSession)
    }
}
