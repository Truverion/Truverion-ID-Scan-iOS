import UIKit

class ResultViewController: UIViewController {
    var result: NSDictionary?

    private let ink = UIColor(red: 13/255, green: 38/255, blue: 33/255, alpha: 1)
    private let outline = UIColor(red: 24/255, green: 117/255, blue: 97/255, alpha: 0.27)
    private let muted = UIColor(red: 0.28, green: 0.39, blue: 0.35, alpha: 1)
    private let surface = UIColor(red: 0.94, green: 0.98, blue: 0.96, alpha: 1)

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "Scan Result"
        let chrome = UINavigationBarAppearance()
        chrome.configureWithOpaqueBackground()
        chrome.backgroundColor = surface
        chrome.titleTextAttributes = [.foregroundColor: ink]
        chrome.shadowColor = ink.withAlphaComponent(0.10)
        navigationItem.standardAppearance = chrome
        navigationItem.scrollEdgeAppearance = chrome
        navigationItem.compactAppearance = chrome
        view.backgroundColor = surface
        let backdrop = ScanResultBackdrop(frame: .zero)
        backdrop.isUserInteractionEnabled = false
        backdrop.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backdrop)
        NSLayoutConstraint.activate([
            backdrop.topAnchor.constraint(equalTo: view.topAnchor),
            backdrop.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backdrop.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backdrop.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        let values = result as? [String: Any] ?? [:]
        let documentName = (values["Document Name"] as? String) ?? "Identity document"
        var summary: [UIView] = [
            label("Document recognized", style: .subheadline, color: UIColor(red: 0.09, green: 0.43, blue: 0.34, alpha: 1)),
            label(documentName, style: .largeTitle, color: ink)
        ]
        if let name = values["Full Name"] as? String, !name.isEmpty {
            summary.append(label(name, style: .title3, color: ink))
        }
        if let issuer = values["Issuing State Code"] as? String, !issuer.isEmpty {
            summary.append(label("Issuing state · \(issuer)", style: .subheadline, color: muted))
        }

        let hero = card(summary, spacing: 9, inset: 22)
        var sections: [UIView] = [hero]
        let images = values["Images"] as? [String: String] ?? [:]
        if let document = decode(images["Document"]) {
            sections.append(card([
                label("Document preview", style: .title2, color: ink),
                preview(document, height: 210, accessibilityLabel: "Scanned document")
            ]))
        }
        if let portrait = decode(images["Portrait"]) {
            sections.append(card([
                label("Document portrait", style: .title2, color: ink),
                preview(portrait, height: 146, accessibilityLabel: "Portrait extracted from the document")
            ]))
        }
        let excluded: Set<String> = ["Images", "Quality", "Position", "MRZ"]
        if let extracted = fieldCard("Extracted fields", values: values.filter { !excluded.contains($0.key) }) {
            sections.append(extracted)
        }
        if let mrz = values["MRZ"] as? [String: Any],
           let machineReadable = fieldCard("Machine-readable zone", values: mrz) {
            sections.append(machineReadable)
        }

        let stack = card(sections, background: .clear, spacing: 14)
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        scroll.addSubview(stack)
        let safe = view.safeAreaLayoutGuide
        let guide = scroll.contentLayoutGuide
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: safe.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: safe.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
            stack.topAnchor.constraint(equalTo: guide.topAnchor),
            stack.bottomAnchor.constraint(equalTo: guide.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor)
        ])
    }

    private func fieldCard(_ title: String, values: [String: Any]) -> UIStackView? {
        var rows: [UIView] = [label(title, style: .title2, color: ink)]
        for key in values.keys.sorted(by: { $0.localizedStandardCompare($1) == .orderedAscending }) {
            guard let value = values[key] as? String, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { continue }
            let field = card([
                label(key, style: .footnote, color: muted),
                label(value, style: .body, color: ink)
            ], background: .clear, spacing: 4, inset: 0)
            let separator = UIView()
            separator.backgroundColor = outline
            separator.heightAnchor.constraint(equalToConstant: 1).isActive = true
            if rows.count > 1 { rows.append(separator) }
            rows.append(field)
        }
        return rows.count > 1 ? card(rows) : nil
    }

    private func label(_ value: String, style: UIFont.TextStyle, color: UIColor) -> UILabel {
        let label = UILabel()
        label.text = value
        label.font = .preferredFont(forTextStyle: style)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = color
        label.numberOfLines = 0
        return label
    }

    private func card(_ views: [UIView], background: UIColor = .white,
                      spacing: CGFloat = 10, inset: CGFloat = 16) -> UIStackView {
        let stack = UIStackView(arrangedSubviews: views)
        stack.axis = .vertical
        stack.spacing = spacing
        stack.backgroundColor = background
        stack.layer.cornerRadius = 20
        stack.layer.cornerCurve = .continuous
        if background == .white {
            stack.layer.borderWidth = 1
            stack.backgroundColor = .clear
            addGlass(to: stack, style: .systemUltraThinMaterialLight, tint: UIColor.white.withAlphaComponent(0.48))
            stack.layer.borderColor = outline.cgColor
        }
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: inset, leading: inset, bottom: inset, trailing: inset)
        return stack
    }

    private func addGlass(to view: UIView, style: UIBlurEffect.Style, tint: UIColor) {
        let glass = UIVisualEffectView(effect: UIBlurEffect(style: style))
        glass.contentView.backgroundColor = tint
        glass.layer.cornerRadius = view.layer.cornerRadius
        glass.layer.cornerCurve = .continuous
        glass.clipsToBounds = true
        glass.isUserInteractionEnabled = false
        glass.translatesAutoresizingMaskIntoConstraints = false
        view.insertSubview(glass, at: 0)
        NSLayoutConstraint.activate([
            glass.topAnchor.constraint(equalTo: view.topAnchor),
            glass.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            glass.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            glass.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func decode(_ encoded: String?) -> UIImage? {
        guard let encoded = encoded, let data = Data(base64Encoded: encoded, options: .ignoreUnknownCharacters) else { return nil }
        return UIImage(data: data)
    }

    private func preview(_ image: UIImage, height: CGFloat, accessibilityLabel: String) -> UIImageView {
        let view = UIImageView(image: image)
        view.contentMode = .scaleAspectFit
        view.backgroundColor = surface
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 1
        view.layer.borderColor = outline.cgColor
        view.clipsToBounds = true
        view.isAccessibilityElement = true
        view.accessibilityLabel = accessibilityLabel
        view.heightAnchor.constraint(equalToConstant: height).isActive = true
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return view
    }
}


private final class ScanResultBackdrop: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    override init(frame: CGRect) {
        super.init(frame: frame)
        guard let gradient = layer as? CAGradientLayer else { return }
        gradient.colors = [
            UIColor(red: 0.88, green: 0.96, blue: 0.92, alpha: 1).cgColor,
            UIColor(red: 0.99, green: 1.0, blue: 0.99, alpha: 1).cgColor,
            UIColor(red: 0.83, green: 0.94, blue: 0.90, alpha: 1).cgColor
        ]
        gradient.startPoint = .zero
        gradient.endPoint = CGPoint(x: 1, y: 1)
    }

    required init?(coder: NSCoder) { return nil }
}
