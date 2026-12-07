import UIKit
import PhotosUI
import UniformTypeIdentifiers

class ViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    private let green = UIColor(red: 24/255, green: 117/255, blue: 97/255, alpha: 1)
    private let mint = UIColor(red: 228/255, green: 245/255, blue: 238/255, alpha: 1)
    private let ink = UIColor(red: 13/255, green: 38/255, blue: 33/255, alpha: 1)

    private var preparedPicker: UIViewController?
    private var splash: UIView?
    private var startedSplash = false
    private var scannerReady = false
    private var homeScroll: UIScrollView?
    static let recognitionQueue = DispatchQueue(label: "tech.truverion.id.recognition", qos: .userInitiated)

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard let splash = splash else {
            prepareGallery()
            return
        }
        guard !startedSplash else { return }
        startedSplash = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self, weak splash] in
            guard let self = self, let splash = splash else { return }
            splash.removeFromSuperview()
            self.splash = nil
            UIAccessibility.post(notification: .screenChanged, argument: nil)
            self.prepareGallery()
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.navigationBar.tintColor = green
        view.backgroundColor = .white
        let splash = UIView(frame: view.bounds)
        splash.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        splash.backgroundColor = .white
        splash.accessibilityViewIsModal = true
        let mark = UIImageView(image: UIImage(named: "img_logo"))
        mark.contentMode = .scaleAspectFit
        mark.translatesAutoresizingMaskIntoConstraints = false
        mark.isAccessibilityElement = true
        mark.accessibilityLabel = "Truverion"
        splash.addSubview(mark)
        view.addSubview(splash)
        NSLayoutConstraint.activate([
            mark.centerXAnchor.constraint(equalTo: splash.centerXAnchor),
            mark.centerYAnchor.constraint(equalTo: splash.centerYAnchor),
            mark.widthAnchor.constraint(equalToConstant: 180),
            mark.heightAnchor.constraint(equalToConstant: 44)
        ])
        self.splash = splash
        buildHome(status: (false, "Preparing scanner…"))
        Self.recognitionQueue.async { [weak self] in
            let status = ViewController.activateSDK()
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.scannerReady = status.ready
                self.buildHome(status: status)
                if self.splash == nil { self.prepareGallery() }
            }
        }
    }

    private func buildHome(status: (ready: Bool, message: String)) {
        homeScroll?.removeFromSuperview()
        view.backgroundColor = UIColor(red: 241/255, green: 248/255, blue: 244/255, alpha: 1)
        let logo = UIImageView(image: UIImage(named: "TruverionLight"))
        logo.contentMode = .scaleAspectFit
        logo.accessibilityLabel = "Truverion"
        logo.isAccessibilityElement = true
        let logoRow = UIStackView(arrangedSubviews: [logo, UIView()])
        logo.widthAnchor.constraint(equalToConstant: 222).isActive = true
        logo.heightAnchor.constraint(equalToConstant: 48).isActive = true

        let hero = card([
            logoRow,
            label("Scan an ID", style: .largeTitle, color: .white),
            label("Digitize an identity document and review its extracted details.", style: .subheadline, color: mint),
            label(status.ready ? "Scanner ready" : status.message, style: .footnote, color: status.ready ? mint :
                UIColor(red: 1, green: 218/255, blue: 153/255, alpha: 1))
        ], background: ink)
        hero.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 30, leading: 22, bottom: 30, trailing: 22)
        let scan = card([
            label("Start a scan", style: .title2),
            label("Use the camera or select a clear photo with all four corners of the document visible.", style: .subheadline),
            button("Open Camera", symbol: "camera", selector: #selector(camera_clicked(_:)), primary: true, enabled: status.ready),
            button("Choose a photo", symbol: "photo", selector: #selector(photo_clicked(_:)), enabled: status.ready)
        ])
        let about = card([
            button("About Truverion", symbol: "book", selector: #selector(openDocumentation))
        ])
        let spacer = UIView()
        let compactSpacer = spacer.heightAnchor.constraint(equalToConstant: 0)
        compactSpacer.priority = UILayoutPriority(249)
        NSLayoutConstraint.activate([spacer.heightAnchor.constraint(greaterThanOrEqualToConstant: 0), compactSpacer])
        let content = card([hero, scan, spacer, about], background: .clear)
        let scroll = UIScrollView()
        homeScroll = scroll
        scroll.translatesAutoresizingMaskIntoConstraints = false
        content.translatesAutoresizingMaskIntoConstraints = false
        if let splash = splash {
            view.insertSubview(scroll, belowSubview: splash)
        } else {
            view.addSubview(scroll)
        }
        scroll.addSubview(content)
        let safe = view.safeAreaLayoutGuide
        let guide = scroll.contentLayoutGuide
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: safe.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: safe.bottomAnchor),
            content.topAnchor.constraint(equalTo: guide.topAnchor),
            content.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
            content.bottomAnchor.constraint(equalTo: guide.bottomAnchor),
            content.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
            content.heightAnchor.constraint(greaterThanOrEqualTo: scroll.frameLayoutGuide.heightAnchor)
        ])
    }

    private static func activateSDK() -> (ready: Bool, message: String) {
        guard let url = Bundle.main.url(forResource: "license", withExtension: "txt"),
              let rawLicense = try? String(contentsOf: url, encoding: .utf8) else {
            return (false, "SDK license missing")
        }
        let license = rawLicense.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !license.isEmpty else { return (false, "SDK license missing") }
        let activation = IDSDK.setActivation(license)
        guard activation == SDK_SUCCESS.rawValue else {
            return (false, "SDK activation failed (\(activation))")
        }
        let initialization = IDSDK.initSDK()
        guard initialization == SDK_SUCCESS.rawValue else {
            return (false, "SDK initialization failed (\(initialization))")
        }
        return (true, "SDK ready")
    }

    private func card(_ views: [UIView], background: UIColor = .white) -> UIStackView {
        let stack = UIStackView(arrangedSubviews: views)
        stack.axis = .vertical
        stack.spacing = 12
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 18, leading: 18, bottom: 18, trailing: 18)
        stack.backgroundColor = background
        stack.layer.cornerRadius = 18
        return stack
    }

    private func label(_ text: String, style: UIFont.TextStyle, color: UIColor? = nil) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = color ?? ink
        label.font = .preferredFont(forTextStyle: style)
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        return label
    }

    private func button(_ title: String, symbol: String, selector: Selector,
                        primary: Bool = false, enabled: Bool = true) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setImage(UIImage(systemName: symbol), for: .normal)
        button.tintColor = primary ? .white : green
        button.backgroundColor = primary ? green : mint
        button.contentHorizontalAlignment = .leading
        button.contentEdgeInsets = UIEdgeInsets(top: 12, left: 14, bottom: 12, right: 22)
        button.titleEdgeInsets = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: -8)
        button.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        button.titleLabel?.adjustsFontForContentSizeCategory = true
        button.titleLabel?.numberOfLines = 0
        button.layer.cornerRadius = 12
        button.layer.shadowColor = ink.cgColor
        button.layer.shadowOpacity = enabled ? 0.18 : 0
        button.layer.shadowOffset = CGSize(width: 0, height: 3)
        button.layer.shadowRadius = 5
        button.isEnabled = enabled
        button.alpha = enabled ? 1 : 0.55
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 48).isActive = true
        button.addTarget(self, action: selector, for: .touchUpInside)
        return button
    }

    @objc private func openDocumentation() {
        UIApplication.shared.open(URL(string: "https://docs.truverion.tech")!)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        super.prepare(for: segue, sender: sender)
        guard segue.identifier == "showCamera", let scanner = segue.destination as? CameraViewController else { return }
        scanner.modalPresentationStyle = .fullScreen
        scanner.onScan = { [weak self] result in self?.showScanResult(result) }
    }

    private func showScanResult(_ result: NSDictionary) {
        guard let destination = storyboard?.instantiateViewController(withIdentifier: "resultViewController") as? ResultViewController else { return }
        destination.result = result
        navigationController?.pushViewController(destination, animated: true)
    }

    @IBAction func camera_clicked(_ sender: Any) {
        performSegue(withIdentifier: "showCamera", sender: 0)
    }
    
    @available(iOS 14, *)
    private func makeGallery() -> PHPickerViewController {
        var configuration = PHPickerConfiguration()
        configuration.filter = .images
        configuration.selectionLimit = 1
        configuration.preferredAssetRepresentationMode = .current
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        return picker
    }

    private func prepareGallery() {
        guard #available(iOS 14, *), scannerReady, splash == nil, preparedPicker == nil, presentedViewController == nil else { return }
        let picker = makeGallery()
        preparedPicker = picker
    }

    @IBAction func photo_clicked(_ sender: Any) {
        if #available(iOS 14, *) {
            let picker = preparedPicker ?? makeGallery()
            preparedPicker = nil
            present(picker, animated: true)
            return
        }
        guard UIImagePickerController.isSourceTypeAvailable(.photoLibrary) else {
            showToast(message: "Photo library unavailable")
            return
        }
        let imagePicker = UIImagePickerController()
        imagePicker.sourceType = .photoLibrary
        imagePicker.delegate = self
        present(imagePicker, animated: true, completion: nil)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        let image = info[.originalImage] as? UIImage
        picker.dismiss(animated: true) { [weak self] in
            self?.recognizePhoto { completion in completion(image) }
        }
    }

    private func recognizePhoto(load: @escaping (@escaping (UIImage?) -> Void) -> Void) {
        let progress = UIAlertController(title: "Reading document…", message: nil, preferredStyle: .alert)
        present(progress, animated: true) { [weak self] in
            load { [weak self] image in
                guard let self = self else { return }
                ViewController.recognitionQueue.async {
                    let result = image.flatMap { Self.readDocumentPhoto($0) }
                    DispatchQueue.main.async {
                        progress.dismiss(animated: true) {
                            guard let result = result else {
                                let message = image == nil
                                    ? "Could not load the photo. Try selecting it again."
                                    : "ID type not recognized. Try a clearer photo of the front."
                                self.showToast(message: message)
                                self.prepareGallery()
                                return
                            }
                            self.showScanResult(result)
                        }
                    }
                }
            }
        }
    }

    private static func readDocumentPhoto(_ image: UIImage) -> NSDictionary? {
        guard image.size.width > 0, image.size.height > 0 else { return nil }
        let photo = uprightPhoto(image, maximumSide: 3000)
        let result = IDSDK.idcardRecognition(photo) as NSDictionary
        if identifiedDocument(result) { return result }

        guard let pixels = photo.cgImage, let region = result["Position"] as? NSDictionary,
              let left = region["x1"] as? NSNumber, let top = region["y1"] as? NSNumber,
              let right = region["x2"] as? NSNumber, let bottom = region["y2"] as? NSNumber else { return nil }
        let width = CGFloat(right.doubleValue - left.doubleValue)
        let height = CGFloat(bottom.doubleValue - top.doubleValue)
        let bounds = CGRect(x: 0, y: 0, width: CGFloat(pixels.width), height: CGFloat(pixels.height))
        let document = CGRect(x: CGFloat(left.doubleValue), y: CGFloat(top.doubleValue), width: width, height: height)
        guard width >= 80, height >= 80, bounds.contains(document) else { return nil }
        let crop = document.insetBy(dx: -width * 0.08, dy: -height * 0.08).integral.intersection(bounds)
        guard crop != bounds, let cropped = pixels.cropping(to: crop) else { return nil }
        let retried = IDSDK.idcardRecognition(UIImage(cgImage: cropped)) as NSDictionary
        return identifiedDocument(retried) ? retried : nil
    }

    private static func identifiedDocument(_ result: NSDictionary) -> Bool {
        guard let name = result["Document Name"] as? String else { return false }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed.caseInsensitiveCompare("Unknown") != .orderedSame
    }

    private static func uprightPhoto(_ image: UIImage, maximumSide: CGFloat) -> UIImage {
        let scale = min(image.scale, maximumSide / max(image.size.width, image.size.height))
        let size = CGSize(width: max(1, (image.size.width * scale).rounded()),
                          height: max(1, (image.size.height * scale).rounded()))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let rect = CGRect(origin: .zero, size: size)
            context.cgContext.setFillColor(UIColor.white.cgColor)
            context.cgContext.fill(rect)
            image.draw(in: rect)
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss(animated: true, completion: nil)
    }

    func showToast(message: String) {
        let toastLabel = UILabel()
        toastLabel.frame = CGRect(x: self.view.frame.size.width / 2 - 150, y: self.view.frame.size.height - 100, width: 300, height: 50)
        toastLabel.textAlignment = .center
        toastLabel.numberOfLines = 2
        toastLabel.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        toastLabel.textColor = UIColor.white
        toastLabel.font = UIFont.systemFont(ofSize: 16)
        toastLabel.text = message
        toastLabel.alpha = 1.0
        view.addSubview(toastLabel)
        
        UIView.animate(withDuration: 3.0, delay: 0.5, options: .curveEaseOut, animations: {
            toastLabel.alpha = 0.0
        }) { (isCompleted) in
            toastLabel.removeFromSuperview()
        }
    }
}



@available(iOS 14, *)
extension ViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true) { [weak self] in
            guard let self = self else { return }
            guard let provider = results.first?.itemProvider else {
                self.prepareGallery()
                return
            }
            self.recognizePhoto { completion in
                provider.loadObject(ofClass: UIImage.self) { image, _ in
                    if let photo = image as? UIImage {
                        completion(photo)
                        return
                    }
                    let type = provider.registeredTypeIdentifiers.first {
                        UTType($0)?.conforms(to: .image) == true
                    } ?? UTType.image.identifier
                    provider.loadDataRepresentation(forTypeIdentifier: type) { data, _ in
                        completion(data.flatMap { UIImage(data: $0) })
                    }
                }
            }
        }
    }
}


final class PortraitNavigationController: UINavigationController {
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation { .portrait }
}
