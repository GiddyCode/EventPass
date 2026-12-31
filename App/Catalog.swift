import Combine
import Foundation

struct Event: Decodable, Hashable {
  var day: String {
    String(time.split(separator: "·").first ?? "").trimmingCharacters(in: .whitespaces)
      .replacingOccurrences(of: ", Jan ", with: " ")
  }
  let id, name, time, venue, category, about: String
}

enum CatalogError: Error, Equatable {
  case invalid
  case status(Int)
}

struct Catalog {
  var session: URLSession = .shared
  var endpoint: String? = ProcessInfo.processInfo.environment["EVENTS_URL"]

  func load() async throws -> [Event] {
    let data: Data
    if let endpoint, !endpoint.isEmpty {
      guard let url = URL(string: endpoint), url.scheme == "https", url.host != nil else {
        throw CatalogError.invalid
      }
      let (body, response) = try await session.data(from: url)
      guard let http = response as? HTTPURLResponse else { throw CatalogError.invalid }
      guard http.statusCode == 200 else { throw CatalogError.status(http.statusCode) }
      data = body
    } else {
      guard let url = Bundle.main.url(forResource: "events", withExtension: "json") else {
        throw CatalogError.invalid
      }
      data = try Data(contentsOf: url)
    }
    return try Self.decode(data)
  }

  static func decode(_ data: Data) throws -> [Event] {
    let events = try JSONDecoder().decode([Event].self, from: data)
    var ids = Set<String>()
    for e in events {
      guard valid(e.id), ids.insert(e.id).inserted,
        [e.name, e.time, e.venue, e.category, e.about].allSatisfy({
          !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && $0.count <= 500
        })
      else { throw CatalogError.invalid }
    }
    return events
  }

  static func valid(_ id: String) -> Bool {
    (1...48).contains(id.count)
      && id.allSatisfy { $0.isASCII && ($0.isLowercase || $0.isNumber || $0 == "-") }
  }
  static func route(_ url: URL) -> String? {
    let id = url.lastPathComponent
    return valid(id) && url.absoluteString == "eventpass://event/" + id ? id : nil
  }
}

@MainActor final class FeedModel {
  enum State {
    case loading
    case ready([Event])
    case failed
  }
  @Published private(set) var state = State.loading
  @Published private(set) var saved: Set<String> = []
  func reloadTickets() async throws { saved = try await Tickets.shared.savedIDs() }
  @Published var day: String?
  private var request: Task<Void, Never>?
  func refresh(_ source: Catalog = Catalog()) {
    request?.cancel()
    state = .loading
    request = Task { [weak self] in
      do {
        let events = try await source.load()
        if !Task.isCancelled { self?.state = .ready(events) }
      } catch { if !Task.isCancelled { self?.state = .failed } }
    }
  }
  deinit { request?.cancel() }
}
