import UIKit

class ResultViewController: UIViewController {
    var result: NSDictionary?

    private let ink = UIColor(red: 13/255, green: 38/255, blue: 33/255, alpha: 1)
    private let green = UIColor(red: 24/255, green: 117/255, blue: 97/255, alpha: 1)
    private let muted = UIColor(red: 73/255, green: 99/255, blue: 90/255, alpha: 1)
    private let surface = UIColor(red: 241/255, green: 248/255, blue: 244/255, alpha: 1)

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "Scan result"
        view.backgroundColor = surface

        let values = result as? [String: Any] ?? [:]
        let documentName = (values["Document Name"] as? String) ?? "Identity document"
        var summary: [UIView] = [
            label("Document recognized", style: .subheadline, color: green),
            label(documentName, style: .largeTitle, color: ink)
        ]
        if let name = values["Full Name"] as? String, !name.isEmpty {
            summary.append(label(name, style: .title3, color: ink))
        }
        if let issuer = values["Issuing State Code"] as? String, !issuer.isEmpty {
            summary.append(label("Issuing state · \(issuer)", style: .subheadline, color: muted))
        }

        var sections: [UIView] = [card(summary)]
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
            ], background: surface, spacing: 4, inset: 12)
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
        stack.layer.cornerRadius = 16
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: inset, leading: inset, bottom: inset, trailing: inset)
        return stack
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
        view.clipsToBounds = true
        view.isAccessibilityElement = true
        view.accessibilityLabel = accessibilityLabel
        view.heightAnchor.constraint(equalToConstant: height).isActive = true
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return view
    }
}
