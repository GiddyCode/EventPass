import Combine
import UIKit

@main class AppDelegate: UIResponder, UIApplicationDelegate {}

class Scene: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?
  var coordinator: Coordinator?
  func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let scene = scene as? UIWindowScene else { return }
    let window = UIWindow(windowScene: scene)
    self.window = window
    let coordinator = Coordinator()
    self.coordinator = coordinator
    window.rootViewController = coordinator.navigation
    window.tintColor = .label
    window.makeKeyAndVisible()
    coordinator.start(connectionOptions.urlContexts.first?.url)
  }
  func scene(_ scene: UIScene, openURLContexts contexts: Set<UIOpenURLContext>) {
    if let url = contexts.first?.url { coordinator?.open(url) }
  }
}

@MainActor final class Coordinator: NSObject, UINavigationControllerDelegate {
  func navigationController(
    _ navigationController: UINavigationController, willShow viewController: UIViewController,
    animated: Bool
  ) {
    navigationController.setNavigationBarHidden(viewController === tabs, animated: animated)
  }
  let navigation = UINavigationController()
  private let feed = Feed()
  private let model = FeedModel()
  private var subscription: AnyCancellable?
  private let tabs = UITabBarController()
  private let wallet = Feed()
  private var pending: String?
  func start(_ url: URL?) {
    navigation.delegate = self
    wallet.wallet = true
    feed.tabBarItem = UITabBarItem(
      title: "Discover", image: UIImage(systemName: "magnifyingglass"), tag: 0)
    wallet.tabBarItem = UITabBarItem(title: "Tickets", image: UIImage(systemName: "ticket"), tag: 1)
    tabs.viewControllers = [feed, wallet]
    tabs.navigationItem.backButtonDisplayMode = .minimal
    navigation.setViewControllers([tabs], animated: false)
    feed.select = { [weak self] event, source in self?.show(event, source: source) }
    feed.filter = { [weak self] in self?.model.day = $0 }
    feed.retry = { [weak self] in
      self?.model.day = nil
      self?.model.refresh()
    }
    wallet.retry = { [weak self] in self?.tabs.selectedIndex = 0 }
    wallet.select = { [weak self] event, source in
      guard let self else { return }
      self.openTicket(event, from: self.tabs, source: source)
    }
    subscription = Publishers.CombineLatest3(model.$state, model.$day, model.$saved).sink {
      [weak self] state, day, saved in
      self?.feed.render(state, day: day, saved: saved)
      self?.wallet.render(state, day: nil, saved: saved)
      if case .ready(let events) = state { self?.resolve(events) }
    }
    if let url { open(url) }
    Task { [self] in
      do { try await model.reloadTickets() } catch { self.storageError() }
      model.refresh()
    }
  }
  func storageError() {
    let alert = UIAlertController(
      title: "Tickets unavailable", message: "Unlock your device and try again.",
      preferredStyle: .alert)
    alert.addAction(
      UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
        Task { do { try await self?.model.reloadTickets() } catch { self?.storageError() } }
      })
    alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
    navigation.present(alert, animated: true)
  }
  func open(_ url: URL) {
    navigation.dismiss(animated: false)
    navigation.popToRootViewController(animated: false)
    tabs.selectedIndex = 0
    pending = Catalog.route(url)
    guard pending != nil else {
      unavailable()
      return
    }
    if case .ready(let events) = model.state { resolve(events) }
  }
  private func resolve(_ events: [Event]) {
    guard let id = pending else { return }
    pending = nil
    guard let event = events.first(where: { $0.id == id }) else {
      unavailable()
      return
    }
    show(event, animated: false)
  }
  private func unavailable() {
    let alert = UIAlertController(
      title: "Event unavailable", message: "Check the link or browse the current lineup.",
      preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "OK", style: .default))
    navigation.present(alert, animated: true)
  }
  private func show(_ event: Event, animated: Bool = true, source: UIView? = nil) {
    let detail = PassPage(event: event, saved: model.saved.contains(event.id))
    detail.book = { [weak self, weak detail] in
      guard let self, let detail else { return }
      self.openTicket(event, from: detail, source: detail.picture)
    }
    push(detail, source: source, animated: animated)
  }
  private func push(_ page: PassPage, source: UIView?, animated: Bool = true) {
    if #available(iOS 18.0, *), source != nil, !UIAccessibility.isReduceMotionEnabled {
      page.preferredTransition = .zoom { [weak source] _ in source }
    }
    navigation.pushViewController(page, animated: animated)
  }
  private func openTicket(_ event: Event, from origin: UIViewController, source: UIView?) {
    Task { [self] in
      let detail = origin as? PassPage
      let saved = model.saved.contains(event.id)
      do {
        let id: UUID
        if saved {
          id = try await Tickets.shared.existing(event.id)
        } else {
          id = try await Tickets.shared.reserve(event.id)
          try await model.reloadTickets()
        }
        let code = try await Tickets.shared.qr(id)
        detail?.reset(saved: true)
        guard navigation.topViewController === origin, detail != nil || tabs.selectedIndex == 1
        else { return }
        let page = PassPage(event: event, ticket: (id, code))
        page.expand = { [weak self] in self?.scan(code) }
        if !saved { UINotificationFeedbackGenerator().notificationOccurred(.success) }
        push(page, source: source)
      } catch {
        if let detail {
          detail.reset(saved: model.saved.contains(event.id), failed: true)
        } else {
          storageError()
        }
      }
    }
  }
  private func scan(_ code: CGImage) {
    let screen = UIViewController()
    screen.modalPresentationStyle = .fullScreen
    screen.view.backgroundColor = .white
    screen.overrideUserInterfaceStyle = .light
    let image = UIImageView(image: UIImage(cgImage: code))
    image.contentMode = .scaleAspectFit
    image.layer.minificationFilter = .nearest
    image.isAccessibilityElement = true
    image.accessibilityLabel = "Demo ticket QR code"
    let close = UIButton(type: .system)
    close.setTitle("Done", for: .normal)
    close.addAction(
      UIAction { [weak screen] _ in screen?.dismiss(animated: true) }, for: .touchUpInside)
    let s = stack(in: screen.view, padding: 12)
    let note = label("Demo only · Not valid for entry", .headline)
    note.textAlignment = .center
    s.addArrangedSubview(image)
    s.addArrangedSubview(note)
    s.addArrangedSubview(close)
    close.heightAnchor.constraint(equalToConstant: 70).isActive = true
    navigation.present(screen, animated: true)
  }
}
