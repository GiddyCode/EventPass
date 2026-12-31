import CoreImage.CIFilterBuiltins
import Security
import UIKit

enum TicketError: Error {
  case storage(OSStatus)
  case rendering
}

actor Tickets {
  static let shared = Tickets()
  private let context = CIContext()
  func savedIDs() throws -> Set<String> {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: "dev.gideonogbonna.EventPass.demo",
      kSecMatchLimit as String: kSecMatchLimitAll,
      kSecReturnAttributes as String: true,
    ]
    var result: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &result)
    if status == errSecItemNotFound { return [] }
    guard status == errSecSuccess, let items = result as? [[String: Any]] else {
      throw TicketError.storage(status)
    }
    return Set(items.compactMap { $0[kSecAttrAccount as String] as? String })
  }

  func reserve(_ event: String) throws -> UUID {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: "dev.gideonogbonna.EventPass.demo",
      kSecAttrAccount as String: event,
    ]
    var ticket = query
    ticket[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
    let id = UUID()
    ticket[kSecValueData as String] = Data(id.uuidString.utf8)
    let status = SecItemAdd(ticket as CFDictionary, nil)
    if status == errSecSuccess { return id }
    guard status == errSecDuplicateItem else { throw TicketError.storage(status) }
    return try existing(event)
  }
  func existing(_ event: String) throws -> UUID {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: "dev.gideonogbonna.EventPass.demo",
      kSecAttrAccount as String: event,
    ]
    var result: CFTypeRef?
    var read = query
    read[kSecReturnData as String] = true
    let code = SecItemCopyMatching(read as CFDictionary, &result)
    guard code == errSecSuccess, let data = result as? Data,
      let saved = UUID(uuidString: String(decoding: data, as: UTF8.self))
    else { throw TicketError.storage(code) }
    return saved
  }

  func qr(_ id: UUID) throws -> CGImage {
    let filter = CIFilter.qrCodeGenerator()
    filter.message = Data("EP-DEMO/1/\(id.uuidString)".utf8)
    guard let raw = filter.outputImage else { throw TicketError.rendering }
    let padded = raw.composited(
      over: CIImage(color: .white).cropped(to: raw.extent.insetBy(dx: -4, dy: -4)))
    let scaled = padded.transformed(by: .init(scaleX: 12, y: 12))
    guard let image = context.createCGImage(scaled, from: scaled.extent) else {
      throw TicketError.rendering
    }
    return image
  }
}
