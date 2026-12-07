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
    private var visibleGuide = CGRect.zero
    private var visibleSize = CGSize.zero
    private var scanGuide = CGRect.zero
    private var previewSize = CGSize.zero
    private var scanHint = ""
    private var displayedOrientation: AVCaptureVideoOrientation?
    private var finished = false
    private var rotating = false
    private var orientationRevision = 0
    private var outputRevision = 0
    private var recognitionInFlight = false
    private var scanning = false

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .allButUpsideDown }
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
        guideBorder.strokeColor = UIColor.white.withAlphaComponent(0.85).cgColor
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

    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        rotating = true
        orientationRevision += 1
        coordinator.animate(alongsideTransition: nil) { [weak self] _ in
            guard let self = self, !self.finished else { return }
            self.rotating = false
            self.displayedOrientation = nil
            self.view.setNeedsLayout()
            self.view.layoutIfNeeded()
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
        let landscape = bounds.width > bounds.height
        let idAspect: CGFloat = 1.586
        let size = landscape
            ? CGSize(width: min(bounds.width, bounds.height * idAspect), height: bounds.height)
            : CGSize(width: bounds.width, height: min(bounds.height, bounds.width / idAspect))
        let window = CGRect(x: (bounds.width - size.width) / 2, y: (bounds.height - size.height) / 2,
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
        let close = UIButton(type: .system)
        close.setImage(UIImage(systemName: "xmark"), for: .normal)
        close.accessibilityLabel = "Close scanner"
        close.tintColor = .white
        close.backgroundColor = UIColor.black.withAlphaComponent(0.65)
        close.layer.cornerRadius = 22
        close.addTarget(self, action: #selector(closeScanner), for: .touchUpInside)
        instruction.text = "Align the ID inside the frame"
        instruction.textColor = .white
        instruction.font = .preferredFont(forTextStyle: .subheadline)
        instruction.textAlignment = .center
        instruction.numberOfLines = 0
        instruction.adjustsFontForContentSizeCategory = true
        instruction.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        instruction.layer.cornerRadius = 10
        instruction.clipsToBounds = true
        for control in [close, instruction] as [UIView] {
            control.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(control)
        }
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            close.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 12),
            close.topAnchor.constraint(equalTo: safe.topAnchor, constant: 12),
            close.widthAnchor.constraint(equalToConstant: 44),
            close.heightAnchor.constraint(equalToConstant: 44),
            instruction.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            instruction.leadingAnchor.constraint(greaterThanOrEqualTo: safe.leadingAnchor, constant: 16),
            instruction.trailingAnchor.constraint(lessThanOrEqualTo: safe.trailingAnchor, constant: -16),
            instruction.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -14),
            instruction.widthAnchor.constraint(greaterThanOrEqualToConstant: 220),
            instruction.heightAnchor.constraint(greaterThanOrEqualToConstant: 36)
        ])
    }

    private var videoOrientation: AVCaptureVideoOrientation {
        switch view.window?.windowScene?.interfaceOrientation {
        case .landscapeLeft: return .landscapeLeft
        case .landscapeRight: return .landscapeRight
        default: return .portrait
        }
    }

    private func updateOrientation(guideRect: CGRect, size: CGSize) {
        guard !rotating, !finished else { return }
        let orientation = videoOrientation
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
        let dismissScanner = {
            self.dismiss(animated: true) {
                if let result = result { completion?(result) }
            }
        }
        if let alert = presentedViewController {
            alert.dismiss(animated: false, completion: dismissScanner)
        } else {
            dismissScanner()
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
                    return
                }
                self.acceptFrame(result, frameSize: CGSize(width: CGFloat(frame.width), height: CGFloat(frame.height)),
                                 revision: revision)
            }
        }
    }

    private func acceptFrame(_ result: NSDictionary, frameSize: CGSize, revision: Int) {
        guard let bounds = documentBounds(result, frameSize: frameSize) else {
            showHint("No ID detected. Show the front of the card.")
            return
        }
        guard fitsGuide(bounds) else {
            showHint(bounds.width < scanGuide.width * 0.78 ? "Move closer to the ID" : "Center the full ID in the guide")
            return
        }
        guard let rawName = result["Document Name"] as? String else {
            showHint("ID type not recognized. Try Choose a photo.")
            return
        }
        let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name.caseInsensitiveCompare("Unknown") != .orderedSame else {
            showHint("ID type not recognized. Try Choose a photo.")
            return
        }
        print(result)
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
        showHint("ID read. Wait a moment.")
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self = self, !self.finished else { return }
            if !self.rotating, revision == self.orientationRevision {
                self.finish(result: result)
            } else {
                self.sessionQueue.async {
                    self.scanHint = ""
                    self.scanning = true
                }
            }
        }
    }
}
