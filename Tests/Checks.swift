import CoreImage
import XCTest

@testable import EventPass

private final class Stub: URLProtocol {
  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
  override func startLoading() {
    let url = request.url!
    if url.path == "/offline" {
      client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
      return
    }
    let response = HTTPURLResponse(
      url: url, statusCode: url.path == "/down" ? 503 : 200, httpVersion: nil, headerFields: nil)!
    client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
    client?.urlProtocol(self, didLoad: Data("[]".utf8))
    client?.urlProtocolDidFinishLoading(self)
  }
  override func stopLoading() {}
}

final class Checks: XCTestCase {
  func testHTTP() async throws {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [Stub.self]
    let session = URLSession(configuration: config)
    defer { session.invalidateAndCancel() }
    func fetch(_ path: String) async throws -> [Event] {
      try await Catalog(session: session, endpoint: "https://example.invalid/" + path).load()
    }
    let empty = try await fetch("ok")
    XCTAssertEqual(empty, [])
    do {
      _ = try await fetch("down")
      XCTFail()
    } catch { XCTAssertEqual(error as? CatalogError, .status(503)) }
    do {
      _ = try await fetch("offline")
      XCTFail()
    } catch { XCTAssertEqual((error as? URLError)?.code, .notConnectedToInternet) }
  }
  func testContract() async throws {
    let events = try await Catalog(endpoint: nil).load()
    XCTAssertEqual(events.first?.id, "pulse")
    XCTAssertThrowsError(try Catalog.decode(Data("[{}]".utf8)))
    let data = try Data(
      contentsOf: XCTUnwrap(Bundle.main.url(forResource: "events", withExtension: "json")))
    let duplicate = String(decoding: data, as: UTF8.self).replacingOccurrences(
      of: "\"form\"", with: "\"pulse\"")
    XCTAssertThrowsError(try Catalog.decode(Data(duplicate.utf8)))
  }
  func testRoutes() {
    XCTAssertEqual(Catalog.route(URL(string: "eventpass://event/blue")!), "blue")
    for suffix in ["blue/more", "blue?x", "blue#x", "%62lue", ""] {
      XCTAssertNil(Catalog.route(URL(string: "eventpass://event/" + suffix)!))
    }
  }
  func testTicket() async throws {
    async let first = Tickets.shared.reserve("test-only")
    async let second = Tickets.shared.reserve("test-only")
    let (a, b) = try await (first, second)
    XCTAssertEqual(a, b)
    let code = try await Tickets.shared.qr(a)
    let detector = try XCTUnwrap(
      CIDetector(ofType: CIDetectorTypeQRCode, context: nil, options: nil))
    let feature = detector.features(in: CIImage(cgImage: code)).first as? CIQRCodeFeature
    XCTAssertEqual(feature?.messageString, "EP-DEMO/1/" + a.uuidString)
  }
  func testDecodePerformance() throws {
    let data = try Data(
      contentsOf: XCTUnwrap(Bundle.main.url(forResource: "events", withExtension: "json")))
    measure {
      for _ in 0..<500 {
        do { _ = try Catalog.decode(data) } catch {
          XCTFail()
          break
        }
      }
    }
  }
}
