# Truverion ID Scan for iOS

Scan a supported identity document with the camera or photo library. Review the document image, portrait, and extracted fields on the results screen.

[Download the Truverion ID Scan iOS SDK](https://drive.google.com/file/d/1dR_9QuA1E8-aUft6_o-AmQ70rBzBMFx_/view?usp=sharing) · [Developer documentation](https://docs.truverion.tech)

## Requirements

- A Mac with Xcode and an Apple development team for device signing.
- A physical iPhone with Developer Mode enabled. The app target is set to iOS 13.0 in Xcode.
- The matching SDK and a license for `tech.truverion.id.rec.ios`.

## Run on an iPhone

1. Download the SDK. Place `idsdk.framework` and `TTVOCRCore.framework` beside `TruverionIDScan.xcodeproj`.
2. Create `license.txt` beside the Xcode project and add a license issued for `tech.truverion.id.rec.ios`.
3. Open `TruverionIDScan.xcodeproj`. In the **IDCardRecognition** app target, choose your development team under **Signing & Capabilities** and enable automatic signing.
4. Select your connected iPhone, run with **⌘R**, and allow camera access when prompted.

## Try the demo

1. When the home screen shows **SDK ready**, tap **Open Camera** or **Choose a Photo**.
2. For a camera scan, fit the document inside the guide and hold it steady.
3. Review the document image, portrait, and extracted fields.

## Sample application walkthrough

![Home, passport card capture, driver license capture, and scan results](docs/Truverion-ID-Scan-iOS-Branded-Walkthrough.webp)

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| Xcode cannot find an SDK framework | Verify the framework names and location beside `TruverionIDScan.xcodeproj`. |
| Xcode cannot sign or install the app | Check the selected development team, device connection, and Developer Mode. |
| SDK activation fails | Check the license file location and confirm the license was issued for `tech.truverion.id.rec.ios`. |
