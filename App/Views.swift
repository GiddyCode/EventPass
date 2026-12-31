import UIKit

func label(_ text: String, _ style: UIFont.TextStyle, _ color: UIColor = .label) -> UILabel {
  let l = UILabel()
  l.font = .preferredFont(forTextStyle: style)
  l.adjustsFontForContentSizeCategory = true
  l.text = text
  l.numberOfLines = 0
  l.textColor = color
  return l
}

func stack(in host: UIView, padding: CGFloat) -> UIStackView {
  let s = UIStackView()
  s.axis = .vertical
  s.spacing = 12
  host.addSubview(s)
  s.translatesAutoresizingMaskIntoConstraints = false
  NSLayoutConstraint.activate([
    s.topAnchor.constraint(equalTo: host.topAnchor, constant: padding),
    s.bottomAnchor.constraint(equalTo: host.bottomAnchor, constant: -padding),
    s.leadingAnchor.constraint(equalTo: host.leadingAnchor, constant: padding),
    s.trailingAnchor.constraint(equalTo: host.trailingAnchor, constant: -padding),
  ])
  return s
}

extension UIColor {
  static let ivory = UIColor(red: 1, green: 0.972, blue: 0.91, alpha: 1)
  static let paper = UIColor {
    $0.userInterfaceStyle == .dark ? UIColor(white: 0.085, alpha: 1) : .ivory
  }
}
func headlineLabel(_ text: String, _ size: CGFloat) -> UILabel {
  let l = label(text, .title1)
  l.font = UIFontMetrics(forTextStyle: .title1).scaledFont(
    for: .systemFont(ofSize: size, weight: .black, width: .compressed))
  return l
}
func row(_ views: UIView...) -> UIStackView {
  let s = UIStackView(arrangedSubviews: views)
  s.alignment = .center
  s.spacing = 12
  return s
}
func rule() -> UIView {
  let v = UIView()
  v.backgroundColor = .label
  v.heightAnchor.constraint(equalToConstant: 1).isActive = true
  return v
}
func art(_ e: Event, _ radius: CGFloat = 14) -> UIImageView {
  let v = UIImageView(image: UIImage(named: e.id) ?? UIImage(named: "frame"))
  v.contentMode = .scaleAspectFill
  v.layer.cornerRadius = radius
  v.clipsToBounds = true
  for axis in [NSLayoutConstraint.Axis.vertical, .horizontal] {
    v.setContentCompressionResistancePriority(.defaultLow, for: axis)
  }
  return v
}

final class Poster: UICollectionViewCell {
  private lazy var column = stack(in: contentView, padding: 0)
  private(set) var picture: UIImageView?
  func configure(_ e: Event, featured: Bool) {
    for subview in column.arrangedSubviews { subview.removeFromSuperview() }
    let image = art(e)
    picture = image
    let arrow = UIImageView(
      image: UIImage(
        systemName: featured ? "arrow.up.right.circle.fill" : "chevron.right",
        withConfiguration: UIImage.SymbolConfiguration(pointSize: featured ? 35 : 16, weight: .bold)
      ))
    arrow.tintColor = .label
    arrow.setContentHuggingPriority(.required, for: .horizontal)
    let info = UIStackView()
    info.axis = .vertical
    info.spacing = 3
    if featured {
      column.addArrangedSubview(image)
      let title = headlineLabel(
        e.name.uppercased().replacingOccurrences(
          of: " ", with: "\n", options: [], range: e.name.uppercased().range(of: " ")), 50)
      title.textColor = .ivory
      title.shadowColor = .black
      title.shadowOffset = CGSize(width: 1, height: 2)
      image.addSubview(title)
      title.translatesAutoresizingMaskIntoConstraints = false
      let aspect = image.heightAnchor.constraint(equalTo: image.widthAnchor, multiplier: 0.78)
      aspect.priority = .defaultHigh
      NSLayoutConstraint.activate([
        aspect, title.topAnchor.constraint(greaterThanOrEqualTo: image.topAnchor, constant: 12),
        title.leadingAnchor.constraint(equalTo: image.leadingAnchor, constant: 14),
        title.bottomAnchor.constraint(equalTo: image.bottomAnchor, constant: -14),
        title.widthAnchor.constraint(lessThanOrEqualTo: image.widthAnchor, multiplier: 0.86),
      ])
      info.addArrangedSubview(label(e.time, .headline))
      info.addArrangedSubview(label(e.venue, .body))
      column.addArrangedSubview(row(info, arrow))
    } else {
      image.widthAnchor.constraint(equalToConstant: 82).isActive = true
      image.heightAnchor.constraint(equalToConstant: 68).isActive = true
      info.addArrangedSubview(headlineLabel(e.name, 29))
      info.addArrangedSubview(label(e.time, .subheadline))
      column.addArrangedSubview(row(image, info, arrow))
    }
    column.addArrangedSubview(rule())
    isAccessibilityElement = true
    accessibilityTraits = .button
    accessibilityLabel = [e.name, e.time, e.venue].joined(separator: ", ")
    accessibilityIdentifier = e.id
  }
  override var isHighlighted: Bool { didSet { contentView.alpha = isHighlighted ? 0.65 : 1 } }
}

final class Feed: UIViewController, UICollectionViewDelegate {
  var select: ((Event, UIView?) -> Void)?
  var retry: (() -> Void)?
  var filter: ((String?) -> Void)?
  var wallet = false
  private var source: UICollectionViewDiffableDataSource<Int, Event>!
  private var list: UICollectionView!
  private let days = UISegmentedControl()
  private var choices = [String]()
  private var first: Event?
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .paper
    let size = NSCollectionLayoutSize(
      widthDimension: .fractionalWidth(1), heightDimension: .estimated(120))
    let section = NSCollectionLayoutSection(
      group: .vertical(layoutSize: size, subitems: [NSCollectionLayoutItem(layoutSize: size)]))
    section.interGroupSpacing = 12
    section.contentInsets = .init(top: 12, leading: 18, bottom: 24, trailing: 18)
    list = UICollectionView(
      frame: .zero, collectionViewLayout: UICollectionViewCompositionalLayout(section: section))
    list.backgroundColor = .clear
    list.delegate = self
    let outer = UIStackView()
    outer.axis = .vertical
    view.addSubview(outer)
    outer.translatesAutoresizingMaskIntoConstraints = false
    let safe = view.safeAreaLayoutGuide
    NSLayoutConstraint.activate([
      outer.topAnchor.constraint(equalTo: safe.topAnchor),
      outer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      outer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      outer.bottomAnchor.constraint(equalTo: view.bottomAnchor),
    ])
    let header = UIView()
    outer.addArrangedSubview(header)
    let h = stack(in: header, padding: 18)
    h.spacing = 6
    let logo = UIImageView(
      image: UIImage(
        systemName: "ticket.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 23)))
    logo.tintColor = .label
    h.addArrangedSubview(
      row(logo, headlineLabel("EventPass", 28), UIView(), label("Toronto", .headline)))
    h.addArrangedSubview(rule())
    let month = headlineLabel(wallet ? "TICKETS" : "JANUARY", 55)
    month.numberOfLines = 1
    month.adjustsFontSizeToFitWidth = true
    month.minimumScaleFactor = 0.45
    let year = label("2027", .title2)
    year.setContentCompressionResistancePriority(.required, for: .horizontal)
    h.addArrangedSubview(row(month, year))
    if !wallet {
      days.addAction(
        UIAction { [weak self] _ in
          guard let self else { return }
          let i = self.days.selectedSegmentIndex
          self.filter?(i > 0 ? self.choices[i - 1] : nil)
        }, for: .valueChanged)
      days.selectedSegmentTintColor = .label
      days.setTitleTextAttributes([.foregroundColor: UIColor.systemBackground], for: .selected)
      h.addArrangedSubview(days)
    }
    outer.addArrangedSubview(list)
    let registration = UICollectionView.CellRegistration<Poster, Event> {
      [weak self] cell, _, event in cell.configure(event, featured: self?.first == event)
    }
    source = UICollectionViewDiffableDataSource(collectionView: list) { collection, index, event in
      collection.dequeueConfiguredReusableCell(using: registration, for: index, item: event)
    }
  }
  func render(_ state: FeedModel.State, day: String?, saved: Set<String>) {
    loadViewIfNeeded()
    var snapshot = NSDiffableDataSourceSnapshot<Int, Event>()
    snapshot.appendSections([0])
    var message: String?
    days.isHidden = true
    list.backgroundView = nil
    switch state {
    case .loading:
      let spinner = UIActivityIndicatorView(style: .large)
      spinner.startAnimating()
      list.backgroundView = spinner
    case .ready(let events):
      let visible = events.filter { wallet ? saved.contains($0.id) : day == nil || $0.day == day }
      if !wallet && !events.isEmpty {
        choices = NSOrderedSet(array: events.map(\.day)).array as? [String] ?? []
        days.removeAllSegments()
        for (i, d) in (["All"] + choices).enumerated() {
          days.insertSegment(withTitle: d, at: i, animated: false)
        }
        days.selectedSegmentIndex = day.flatMap { choices.firstIndex(of: $0) }.map { $0 + 1 } ?? 0
        days.isHidden = false
      }
      first = wallet ? nil : visible.first
      snapshot.appendItems(visible)
      snapshot.reconfigureItems(visible)
      if visible.isEmpty {
        message = wallet ? "No passes yet. Browse events" : "No events yet. Refresh"
      }
    case .failed: message = "Couldn’t load events. Retry"
    }
    if let message {
      let button = UIButton(type: .system)
      button.setTitle(message, for: .normal)
      button.addAction(UIAction { [weak self] _ in self?.retry?() }, for: .touchUpInside)
      list.backgroundView = button
    }
    source.apply(snapshot, animatingDifferences: false)
  }
  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    if let e = source.itemIdentifier(for: indexPath) {
      select?(e, (collectionView.cellForItem(at: indexPath) as? Poster)?.picture)
    }
  }
}

final class Perforation: UIView {
  override func draw(_ rect: CGRect) {
    let path = UIBezierPath()
    path.move(to: CGPoint(x: 16, y: bounds.midY))
    path.addLine(to: CGPoint(x: bounds.width - 16, y: bounds.midY))
    path.setLineDash([6, 5], count: 2, phase: 0)
    UIColor.black.setStroke()
    path.stroke()
    UIColor(white: 0.08, alpha: 1).setFill()
    for x in [0, bounds.width] {
      UIBezierPath(ovalIn: CGRect(x: x - 11, y: 0, width: 22, height: 22)).fill()
    }
  }
}

final class PassPage: UIViewController {
  var book: (() -> Void)?
  var expand: (() -> Void)?
  let action = UIButton(configuration: .filled())
  let picture: UIImageView
  let warning = label("Couldn’t open this ticket. Unlock your device and retry.", .body, .systemRed)
  init(event e: Event, saved: Bool = false, ticket: (UUID, CGImage)? = nil) {
    picture = art(e, ticket == nil ? 0 : 12)
    super.init(nibName: nil, bundle: nil)
    navigationItem.backButtonDisplayMode = .minimal
    let scroll = UIScrollView()
    view.backgroundColor = .paper
    view.addSubview(scroll)
    scroll.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      scroll.topAnchor.constraint(equalTo: view.topAnchor),
      scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
    ])
    let pad: CGFloat = ticket == nil ? 0 : 18
    let body = stack(in: scroll, padding: pad)
    body.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -2 * pad)
      .isActive = true
    if let (id, code) = ticket {
      title = "Your ticket"
      overrideUserInterfaceStyle = .dark
      view.backgroundColor = UIColor(white: 0.08, alpha: 1)
      scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true
      body.backgroundColor = .ivory
      body.layer.cornerRadius = 22
      body.overrideUserInterfaceStyle = .light
      let top = UIView()
      body.addArrangedSubview(top)
      let s = stack(in: top, padding: 16)
      s.spacing = 7
      s.addArrangedSubview(picture)
      picture.heightAnchor.constraint(equalTo: picture.widthAnchor, multiplier: 0.44).isActive =
        true
      s.addArrangedSubview(headlineLabel(e.name, 43))
      s.addArrangedSubview(label(e.time + "\n" + e.venue + ", Toronto", .headline))
      let seam = Perforation()
      seam.backgroundColor = .clear
      seam.heightAnchor.constraint(equalToConstant: 22).isActive = true
      body.addArrangedSubview(seam)
      let qr = UIImageView(image: UIImage(cgImage: code))
      qr.layer.minificationFilter = .nearest
      qr.contentMode = .scaleAspectFit
      body.addArrangedSubview(qr)
      qr.heightAnchor.constraint(equalTo: body.widthAnchor, multiplier: 0.59).isActive = true
      qr.isAccessibilityElement = true
      qr.accessibilityIdentifier = "qr"
      qr.accessibilityLabel = "Enlarge demo QR code"
      qr.accessibilityTraits = .button
      qr.isUserInteractionEnabled = true
      qr.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(enlarge)))
      let ref = label(String(id.uuidString.prefix(8)), .headline)
      ref.font = .monospacedSystemFont(ofSize: 18, weight: .bold)
      ref.accessibilityIdentifier = "reference"
      ref.textAlignment = .center
      body.addArrangedSubview(ref)
      let caption = label("Tap code to enlarge · Demo only\nNot valid for entry\n", .footnote)
      caption.textAlignment = .center
      body.addArrangedSubview(caption)
      if !UIAccessibility.isReduceMotionEnabled {
        qr.alpha = 0
        UIView.animate(withDuration: 0.32, delay: 0.25, options: []) { qr.alpha = 1 }
      }
    } else {
      scroll.contentInsetAdjustmentBehavior = .never
      body.addArrangedSubview(picture)
      picture.heightAnchor.constraint(equalTo: picture.widthAnchor, multiplier: 0.92).isActive =
        true
      let panel = UIView()
      body.addArrangedSubview(panel)
      let content = stack(in: panel, padding: 20)
      content.spacing = 14
      content.addArrangedSubview(
        label(
          e.category.uppercased(), .headline,
          UIColor {
            $0.userInterfaceStyle == .dark
              ? .systemOrange : UIColor(red: 0.7, green: 0.12, blue: 0.04, alpha: 1)
          }))
      content.addArrangedSubview(headlineLabel(e.name, 48))
      for (symbol, text) in [
        ("calendar", e.time + " ET · 2027"), ("mappin.and.ellipse", e.venue + ", Toronto"),
      ] {
        let icon = UIImageView(image: UIImage(systemName: symbol))
        icon.tintColor = .label
        icon.widthAnchor.constraint(equalToConstant: 24).isActive = true
        content.addArrangedSubview(row(icon, label(text, .headline)))
      }
      content.addArrangedSubview(rule())
      content.addArrangedSubview(label(e.about, .body))
      action.configuration?.image = UIImage(systemName: "ticket")
      action.configuration?.imagePadding = 10
      action.configuration?.baseBackgroundColor = .label
      action.configuration?.baseForegroundColor = .systemBackground
      action.configuration?.buttonSize = .large
      action.configuration?.cornerStyle = .capsule
      action.accessibilityIdentifier = "booking"
      action.addAction(
        UIAction { [weak self] _ in
          self?.action.isEnabled = false
          self?.action.configuration?.showsActivityIndicator = true
          self?.book?()
        }, for: .touchUpInside)
      let note = label("Demo ticket · No payment required", .footnote, .secondaryLabel)
      note.textAlignment = .center
      let footer = UIStackView(arrangedSubviews: [warning, action, note])
      footer.axis = .vertical
      footer.spacing = 9
      footer.translatesAutoresizingMaskIntoConstraints = false
      view.addSubview(footer)
      NSLayoutConstraint.activate([
        footer.bottomAnchor.constraint(
          equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
        footer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
        footer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        scroll.bottomAnchor.constraint(equalTo: footer.topAnchor, constant: -8),
      ])
      reset(saved: saved)
    }
  }
  @objc private func enlarge() { expand?() }
  func reset(saved: Bool, failed: Bool = false) {
    action.configuration?.title = saved ? "View my ticket" : "Book demo ticket"
    action.configuration?.showsActivityIndicator = false
    action.isEnabled = true
    warning.isHidden = !failed
    if failed { UIAccessibility.post(notification: .announcement, argument: warning.text) }
  }
  required init?(coder: NSCoder) { fatalError() }
}
