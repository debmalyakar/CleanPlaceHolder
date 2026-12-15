//
//  File.swift
//  NetworkingKit
//
//  Created by debmalyakar on 14/12/26.
//

import Foundation
@testable import NetworkingKit

class MockUrlSession : URLSessionProtocol {
    
    var urls : [URL] = []
    
    var result : Result<(Data, URLResponse), Error>?
    
    init(result: Result<(Data, URLResponse), Error>?) {
        self.result = result
    }
    
    func data(from url: URL, delegate: (any URLSessionTaskDelegate)? = nil) async throws -> (Data, URLResponse) {
        urls.append(url)
        guard let result else {
            return (Data(),HTTPURLResponse(
                url: url,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!)
        }
        switch result {
        case .success(let (data , response)):
            return (data, response)
        case .failure(let error):
            throw error
        }
    }
}
// Helper methods
extension MockUrlSession {
   static func success(statusCode : Int , data : Data)-> MockUrlSession{
        let httpResponse = HTTPURLResponse(
            url: URL(string: "https://example.com")!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
        return MockUrlSession(result: .success((data, httpResponse)))
    }
    static func failure(error : Error)-> MockUrlSession{
        return MockUrlSession(result:.failure(error))
    }

    static func getDummyUrlSession() -> MockUrlSession {
        return MockUrlSession(result: nil)
    }
}
     
