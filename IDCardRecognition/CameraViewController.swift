import UIKit
import AVFoundation
import CoreImage

final class CameraViewController: UIViewController, AVCaptureVideoDataOutputSampleBufferDelegate {
    var onScan: ((NSDictionary) -> Void)?

    private let session = AVCaptureSession()
    private let sessionQueue = DispatchQueue(label: "tech.truverion.id.camera")
    private let output = AVCaptureVideoDataOutput()
    private let context = CIContext()
    private lazy var preview = AVCaptureVideoPreviewLayer(session: session)
    private let guide = CAShapeLayer()
    private let guideBorder = CAShapeLayer()
    private let instruction = UILabel()
    private let documentLabel = UILabel()
    private var badgeExpiry: DispatchWorkItem?
    private let guidance = UIStackView()
    private var visibleGuide = CGRect.zero
    private var visibleSize = CGSize.zero
    private var scanGuide = CGRect.zero
    private var previewSize = CGSize.zero
    private var scanHint = ""
    private var displayedOrientation: AVCaptureVideoOrientation?
    private var finished = false
    private var orientationRevision = 0
    private var outputRevision = 0
    private var recognitionInFlight = false
    private var scanning = false

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
    override var shouldAutorotate: Bool { false }
    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation { .portrait }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        preview.videoGravity = .resizeAspectFill
        view.layer.addSublayer(preview)
        guide.fillRule = .evenOdd
        guide.fillColor = UIColor.black.withAlphaComponent(0.34).cgColor
        view.layer.addSublayer(guide)
        guideBorder.fillColor = UIColor.clear.cgColor
        guideBorder.strokeColor = UIColor.white.withAlphaComponent(0.84).cgColor
        guideBorder.lineWidth = 2
        view.layer.addSublayer(guideBorder)
        installControls()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AVCaptureDevice.requestAccess(for: .video) { [weak self] allowed in
            DispatchQueue.main.async {
                guard let self = self, !self.finished else { return }
                if allowed {
                    self.sessionQueue.async { self.startCamera() }
                } else {
                    self.showCameraError("Allow camera access in Settings to scan an ID.")
                }
            }
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let bounds = view.bounds
        guard bounds.width > 0, bounds.height > 0 else { return }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        preview.frame = bounds
        guide.frame = bounds
        let idAspect: CGFloat = 1.586
        let safe = view.safeAreaLayoutGuide.layoutFrame
        let width = min(safe.width * 0.96, safe.height * 0.40 * idAspect)
        let size = CGSize(width: width, height: width / idAspect)
        let window = CGRect(x: bounds.midX - size.width / 2, y: bounds.midY - size.height / 2,
                            width: size.width, height: size.height)
        let path = UIBezierPath(rect: guide.bounds)
        let opening = UIBezierPath(roundedRect: window.insetBy(dx: 1, dy: 1), cornerRadius: 14)
        path.append(opening)
        guide.path = path.cgPath
        guideBorder.frame = bounds
        guideBorder.path = opening.cgPath
        CATransaction.commit()
        updateOrientation(guideRect: window, size: bounds.size)
    }

    private func installControls() {
        let close = IDScanButton(type: .system)
        close.setImage(UIImage(systemName: "xmark"), for: .normal)
        close.accessibilityLabel = "Close scanner"
        close.tintColor = .white
        let closeGlass = glass(radius: 22)
        let hintGlass = glass(radius: 16)
        closeGlass.contentView.addSubview(close)
        hintGlass.contentView.addSubview(instruction)
        close.translatesAutoresizingMaskIntoConstraints = false
        instruction.translatesAutoresizingMaskIntoConstraints = false
        close.addTarget(self, action: #selector(closeScanner), for: .touchUpInside)
        instruction.text = "Align the ID inside the frame"
        instruction.textColor = .white
        instruction.font = .preferredFont(forTextStyle: .subheadline)
        instruction.textAlignment = .center
        instruction.numberOfLines = 0
        instruction.adjustsFontForContentSizeCategory = true
        for control in [closeGlass, hintGlass] {
            control.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(control)
        }
        let safe = view.safeAreaLayoutGuide
        installGuidance(closeGlass: closeGlass, safe: safe)
        NSLayoutConstraint.activate([
            close.topAnchor.constraint(equalTo: closeGlass.topAnchor),
            close.bottomAnchor.constraint(equalTo: closeGlass.bottomAnchor),
            close.leadingAnchor.constraint(equalTo: closeGlass.leadingAnchor),
            close.trailingAnchor.constraint(equalTo: closeGlass.trailingAnchor),
            instruction.topAnchor.constraint(equalTo: hintGlass.topAnchor, constant: 8),
            instruction.bottomAnchor.constraint(equalTo: hintGlass.bottomAnchor, constant: -8),
            instruction.leadingAnchor.constraint(equalTo: hintGlass.leadingAnchor, constant: 14),
            instruction.trailingAnchor.constraint(equalTo: hintGlass.trailingAnchor, constant: -14),
            closeGlass.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 12),
            closeGlass.topAnchor.constraint(equalTo: safe.topAnchor, constant: 12),
            close.widthAnchor.constraint(equalToConstant: 44),
            close.heightAnchor.constraint(equalToConstant: 44),
            hintGlass.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            hintGlass.leadingAnchor.constraint(greaterThanOrEqualTo: safe.leadingAnchor, constant: 16),
            hintGlass.trailingAnchor.constraint(lessThanOrEqualTo: safe.trailingAnchor, constant: -16),
            hintGlass.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -14),
            instruction.heightAnchor.constraint(greaterThanOrEqualToConstant: 36)
        ])
    }

    private func installGuidance(closeGlass: UIView, safe: UILayoutGuide) {
        let title = UILabel()
        title.text = "Front of your document"
        title.textColor = .white
        title.font = UIFontMetrics(forTextStyle: .headline).scaledFont(for: .systemFont(ofSize: 20, weight: .bold))
        title.textAlignment = .center
        title.adjustsFontSizeToFitWidth = true
        title.minimumScaleFactor = 0.75
        title.accessibilityTraits.insert(.header)
        title.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(title)
        title.numberOfLines = 1

        documentLabel.text = nil
        documentLabel.textAlignment = .center
        documentLabel.textColor = IDScanStyle.accent
        documentLabel.font = Self.documentTypeFont
        documentLabel.numberOfLines = 0

        guidance.axis = .vertical
        guidance.alignment = .leading
        guidance.spacing = 7
        guidance.isLayoutMarginsRelativeArrangement = true
        guidance.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14)
        let documentBadge = glass(radius: 10)
        documentBadge.contentView.addSubview(documentLabel)
        documentLabel.translatesAutoresizingMaskIntoConstraints = false
        documentBadge.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(documentBadge)
        let badgeWidth = documentBadge.widthAnchor.constraint(equalToConstant: 220)
        let badgeHeight = documentBadge.heightAnchor.constraint(equalToConstant: 50)
        badgeWidth.priority = .defaultLow
        badgeHeight.priority = .defaultLow
        NSLayoutConstraint.activate([badgeWidth, badgeHeight])
        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            title.centerYAnchor.constraint(equalTo: closeGlass.centerYAnchor),
            title.leadingAnchor.constraint(greaterThanOrEqualTo: closeGlass.trailingAnchor, constant: 8),
            documentBadge.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 18),
            documentBadge.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            documentBadge.leadingAnchor.constraint(greaterThanOrEqualTo: safe.leadingAnchor, constant: 20),
            documentBadge.widthAnchor.constraint(greaterThanOrEqualToConstant: 220),
            documentBadge.heightAnchor.constraint(greaterThanOrEqualToConstant: 50),
            documentLabel.topAnchor.constraint(equalTo: documentBadge.contentView.topAnchor, constant: 5),
            documentLabel.bottomAnchor.constraint(equalTo: documentBadge.contentView.bottomAnchor, constant: -5),
            documentLabel.leadingAnchor.constraint(equalTo: documentBadge.contentView.leadingAnchor, constant: 10),
            documentLabel.trailingAnchor.constraint(equalTo: documentBadge.contentView.trailingAnchor, constant: -10)
        ])
        for (symbol, message) in [
            ("sun.max", "Find an area with good lighting"),
            ("eye", "All details must be easily readable"),
            ("nosign", "Avoid screen captures")
        ] {
            let icon = UIImageView(image: UIImage(systemName: symbol))
            icon.tintColor = .white
            icon.contentMode = .scaleAspectFit
            icon.widthAnchor.constraint(equalToConstant: 18).isActive = true
            let text = UILabel()
            text.text = message
            text.textColor = .white
            text.font = .preferredFont(forTextStyle: .body)
            text.textAlignment = .left
            text.numberOfLines = 0
            let row = UIStackView(arrangedSubviews: [icon, text])
            row.spacing = 8
            row.alignment = .center
            guidance.addArrangedSubview(row)
        }
        guidance.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(guidance)
        NSLayoutConstraint.activate([
            guidance.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            guidance.widthAnchor.constraint(lessThanOrEqualTo: safe.widthAnchor, constant: -24)
        ])
        guidance.topAnchor.constraint(equalTo: documentBadge.bottomAnchor, constant: 8).isActive = true
        guidance.layer.shadowColor = UIColor.black.cgColor
        guidance.layer.shadowOpacity = 0.9
        guidance.layer.shadowRadius = 4
        guidance.layer.shadowOffset = CGSize(width: 0, height: 1)
    }

    private func glass(radius: CGFloat) -> UIVisualEffectView {
        let glass = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
        glass.contentView.backgroundColor = UIColor.black.withAlphaComponent(0.34)
        glass.layer.cornerRadius = radius
        glass.layer.cornerCurve = .continuous
        glass.layer.borderWidth = 1
        glass.layer.borderColor = UIColor.white.withAlphaComponent(0.35).cgColor
        glass.clipsToBounds = true
        return glass
    }

    private func updateOrientation(guideRect: CGRect, size: CGSize) {
        guard !finished else { return }
        let orientation: AVCaptureVideoOrientation = .portrait
        guard orientation != displayedOrientation || guideRect != visibleGuide || size != visibleSize else { return }
        displayedOrientation = orientation
        visibleGuide = guideRect
        visibleSize = size
        orientationRevision += 1
        let revision = orientationRevision
        sessionQueue.async {
            if let connection = self.preview.connection, connection.isVideoOrientationSupported {
                connection.videoOrientation = orientation
            }
            if let connection = self.output.connection(with: .video), connection.isVideoOrientationSupported {
                connection.videoOrientation = orientation
            }
            self.scanGuide = guideRect
            self.previewSize = size
            self.outputRevision = revision
        }
    }

    private func startCamera() {
        guard !session.isRunning else { return }
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input), session.canAddOutput(output) else {
            DispatchQueue.main.async { self.showCameraError("The rear camera is unavailable.") }
            return
        }
        session.beginConfiguration()
        if session.canSetSessionPreset(.high) { session.sessionPreset = .high }
        session.addInput(input)
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: sessionQueue)
        session.addOutput(output)
        session.commitConfiguration()
        session.startRunning()
        DispatchQueue.main.async {
            guard !self.finished else { return }
            self.displayedOrientation = nil
            self.view.setNeedsLayout()
            self.view.layoutIfNeeded()
            self.sessionQueue.async { self.scanning = true }
        }
    }

    private func showCameraError(_ message: String) {
        guard !finished else { return }
        let alert = UIAlertController(title: "Camera unavailable", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Close", style: .cancel) { [weak self] _ in self?.closeScanner() })
        present(alert, animated: true)
    }

    @objc private func closeScanner() {
        finish(result: nil)
    }

    private func finish(result: NSDictionary?) {
        guard !finished else { return }
        finished = true
        let completion = onScan
        orientationRevision += 1
        sessionQueue.async {
            self.scanning = false
            self.session.stopRunning()
        }
        let presenter = presentingViewController
        let afterDismissal = {
            if let result = result { completion?(result) }
        }
        if let presenter = presenter {
            presenter.dismiss(animated: result != nil, completion: afterDismissal)
        } else {
            dismiss(animated: false, completion: afterDismissal)
        }
    }

    private func documentBounds(_ result: NSDictionary, frameSize: CGSize) -> CGRect? {
        guard let position = result["Position"] as? NSDictionary,
              let left = position["x1"] as? NSNumber, let right = position["x2"] as? NSNumber,
              let top = position["y1"] as? NSNumber, let bottom = position["y2"] as? NSNumber,
              !scanGuide.isEmpty, frameSize.width > 0, frameSize.height > 0 else { return nil }
        let width = CGFloat(right.doubleValue - left.doubleValue)
        let height = CGFloat(bottom.doubleValue - top.doubleValue)
        guard width > 0, height > 0 else { return nil }

        // Map SDK image coordinates into the aspect-fill camera preview.
        let scale = max(previewSize.width / frameSize.width, previewSize.height / frameSize.height)
        let document = CGRect(
            x: CGFloat(left.doubleValue) * scale + (previewSize.width - frameSize.width * scale) / 2,
            y: CGFloat(top.doubleValue) * scale + (previewSize.height - frameSize.height * scale) / 2,
            width: width * scale, height: height * scale
        )
        return document
    }

    private func fitsGuide(_ document: CGRect) -> Bool {
        let tolerance = CGVector(dx: scanGuide.width * 0.08, dy: scanGuide.height * 0.08)
        return document.width >= scanGuide.width * 0.78 &&
            scanGuide.insetBy(dx: -tolerance.dx, dy: -tolerance.dy).contains(document) &&
            CGRect(origin: .zero, size: previewSize).contains(document)
    }

    private func showHint(_ text: String) {
        guard text != scanHint else { return }
        scanHint = text
        DispatchQueue.main.async {
            guard !self.finished else { return }
            self.instruction.accessibilityLabel = nil
            self.instruction.text = text
        }
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard scanning, !recognitionInFlight, !scanGuide.isEmpty,
              let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let revision = outputRevision
        recognitionInFlight = true
        ViewController.recognitionQueue.async {
            let image = CIImage(cvPixelBuffer: buffer)
            let frame = self.context.createCGImage(image, from: image.extent)
            let result = frame.map { IDSDK.idcardRecognition(UIImage(cgImage: $0)) as NSDictionary }
            self.sessionQueue.async {
                self.recognitionInFlight = false
                guard self.scanning, revision == self.outputRevision else { return }
                guard let frame = frame, let result = result else {
                    DispatchQueue.main.async {
                        guard !self.finished, revision == self.orientationRevision else { return }
                        self.clearLiveBadge()
                    }
                    return
                }
                self.acceptFrame(result, frameSize: CGSize(width: CGFloat(frame.width), height: CGFloat(frame.height)),
                                 revision: revision)
            }
        }
    }

    private func acceptFrame(_ result: NSDictionary, frameSize: CGSize, revision: Int) {
        let name = (result["Document Name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        let recognizedName: String? = name.flatMap { value in
            value.isEmpty || value.caseInsensitiveCompare("Unknown") == .orderedSame ? nil : value
        }
        let flag = Self.countryFlag(result["Issuing State Code"] as? String)
        let bounds = documentBounds(result, frameSize: frameSize)
        let visibleDocument = bounds.map { CGRect(origin: .zero, size: previewSize).contains($0) } ?? false
        let badgeName = visibleDocument && !flag.isEmpty ? recognizedName : nil
        DispatchQueue.main.async {
            guard !self.finished, revision == self.orientationRevision else { return }
            guard let name = badgeName else {
                self.clearLiveBadge()
                return
            }
            self.guideBorder.strokeColor = IDScanStyle.accent.cgColor
            self.badgeExpiry?.cancel()
            let expiry = DispatchWorkItem { [weak self] in
                guard let self = self, !self.finished else { return }
                self.clearLiveBadge()
            }
            self.badgeExpiry = expiry
            DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: expiry)
            let badge = NSMutableAttributedString(string: flag + "  ", attributes: [
                .font: UIFontMetrics(forTextStyle: .headline).scaledFont(for: .systemFont(ofSize: 30))
            ])
            badge.append(NSAttributedString(string: name, attributes: [
                .font: Self.documentTypeFont,
                .foregroundColor: IDScanStyle.accent
            ]))
            if self.documentLabel.attributedText?.isEqual(to: badge) != true {
                self.documentLabel.attributedText = badge
            }
        }
        guard let bounds = bounds else {
            showHint("No ID detected. Show the front of the card.")
            return
        }
        guard fitsGuide(bounds) else {
            showHint(bounds.width < scanGuide.width * 0.78 ? "Move closer to the ID" : "Center the full ID in the guide")
            return
        }
        guard recognizedName != nil else {
            showHint("ID type not recognized. Try Choose a Photo.")
            return
        }
        let excluded: Set<String> = ["Images", "Position", "Quality", "Document Name", "Issuing State Code", "MRZ"]
        let fieldCount = result.reduce(0) { count, field in
            guard let key = field.key as? String, !excluded.contains(key), let value = field.value as? String,
                  !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  value.trimmingCharacters(in: .whitespacesAndNewlines).caseInsensitiveCompare("Unknown") != .orderedSame else { return count }
            return count + 1
        }
        guard fieldCount >= 4 else {
            showHint("Hold steady. Reading more ID details…")
            return
        }

        scanning = false
        DispatchQueue.main.async { [weak self] in
            guard let self = self, !self.finished else { return }
            self.showReadProgress(result: result, revision: revision)
        }
    }

    private func clearLiveBadge() {
        badgeExpiry?.cancel()
        badgeExpiry = nil
        documentLabel.attributedText = nil
        guideBorder.strokeColor = UIColor.white.withAlphaComponent(0.84).cgColor
    }

    private func showReadProgress(result: NSDictionary, revision: Int) {
        badgeExpiry?.cancel()
        badgeExpiry = nil
        for second in 0...3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(second)) { [weak self] in
                guard let self = self, !self.finished else { return }
                guard revision == self.orientationRevision else {
                    if second == 3 {
                        self.clearLiveBadge()
                        self.sessionQueue.async {
                            self.scanHint = ""
                            self.scanning = true
                        }
                    }
                    return
                }
                if second == 3 {
                    self.finish(result: result)
                    return
                }

                // Reserve both dot positions from the first frame so the message never shifts.
                let message = NSMutableAttributedString(string: "ID read. Wait a moment.",
                                                        attributes: [.foregroundColor: UIColor.white])
                for dot in 0..<2 {
                    message.append(NSAttributedString(string: " .", attributes: [
                        .foregroundColor: dot < second ? UIColor.white : UIColor.clear
                    ]))
                }
                self.instruction.attributedText = message
                self.instruction.accessibilityLabel = "ID read. Wait a moment."
                self.guideBorder.strokeColor = IDScanStyle.accent.cgColor
            }
        }
    }

    private static var documentTypeFont: UIFont {
        UIFontMetrics(forTextStyle: .headline).scaledFont(for: .systemFont(ofSize: 21, weight: .semibold))
    }

    private static func countryFlag(_ issuer: String?) -> String {
        guard let issuer = issuer else { return "" }
        let code = issuer.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let region = code == "D" ? "DE" : (countryCodes[code] ?? code)
        guard Locale.isoRegionCodes.contains(region) else { return "" }
        return region.unicodeScalars.compactMap { UnicodeScalar(127397 + $0.value) }
            .map { String($0) }.joined()
    }

    // ISO 3166-1 alpha-3 codes paired with their alpha-2 equivalents.
    private static let countryCodes: [String: String] = {
        let pairs = """
        ABWAW AFGAF AGOAO AIAAI ALAAX ALBAL ANDAD AREAE ARGAR ARMAM ASMAS ATAAQ ATFTF ATGAG AUSAU AUTAT
        AZEAZ BDIBI BELBE BENBJ BESBQ BFABF BGDBD BGRBG BHRBH BHSBS BIHBA BLMBL BLRBY BLZBZ BMUBM BOLBO
        BRABR BRBBB BRNBN BTNBT BVTBV BWABW CAFCF CANCA CCKCC CHECH CHLCL CHNCN CIVCI CMRCM CODCD COGCG
        COKCK COLCO COMKM CPVCV CRICR CUBCU CUWCW CXRCX CYMKY CYPCY CZECZ DEUDE DJIDJ DMADM DNKDK DOMDO
        DZADZ ECUEC EGYEG ERIER ESHEH ESPES ESTEE ETHET FINFI FJIFJ FLKFK FRAFR FROFO FSMFM GABGA GBRGB
        GEOGE GGYGG GHAGH GIBGI GINGN GLPGP GMBGM GNBGW GNQGQ GRCGR GRDGD GRLGL GTMGT GUFGF GUMGU GUYGY
        HKGHK HMDHM HNDHN HRVHR HTIHT HUNHU IDNID IMNIM INDIN IOTIO IRLIE IRNIR IRQIQ ISLIS ISRIL ITAIT
        JAMJM JEYJE JORJO JPNJP KAZKZ KENKE KGZKG KHMKH KIRKI KNAKN KORKR KWTKW LAOLA LBNLB LBRLR LBYLY
        LCALC LIELI LKALK LSOLS LTULT LUXLU LVALV MACMO MAFMF MARMA MCOMC MDAMD MDGMG MDVMV MEXMX MHLMH
        MKDMK MLIML MLTMT MMRMM MNEME MNGMN MNPMP MOZMZ MRTMR MSRMS MTQMQ MUSMU MWIMW MYSMY MYTYT NAMNA
        NCLNC NERNE NFKNF NGANG NICNI NIUNU NLDNL NORNO NPLNP NRUNR NZLNZ OMNOM PAKPK PANPA PCNPN PERPE
        PHLPH PLWPW PNGPG POLPL PRIPR PRKKP PRTPT PRYPY PSEPS PYFPF QATQA REURE ROURO RUSRU RWARW SAUSA
        SDNSD SENSN SGPSG SGSGS SHNSH SJMSJ SLBSB SLESL SLVSV SMRSM SOMSO SPMPM SRBRS SSDSS STPST SURSR
        SVKSK SVNSI SWESE SWZSZ SXMSX SYCSC SYRSY TCATC TCDTD TGOTG THATH TJKTJ TKLTK TKMTM TLSTL TONTO
        TTOTT TUNTN TURTR TUVTV TWNTW TZATZ UGAUG UKRUA UMIUM URYUY USAUS UZBUZ VATVA VCTVC VENVE VGBVG
        VIRVI VNMVN VUTVU WLFWF WSMWS YEMYE ZAFZA ZMBZM ZWEZW
        """
        return Dictionary(uniqueKeysWithValues: pairs.split(whereSeparator: { $0.isWhitespace }).map {
            (String($0.prefix(3)), String($0.suffix(2)))
        })
    }()

}
