# Truverion ID Scan for iOS

ID Scan recognizes identity documents from the camera or photo library and shows the document and extracted fields. The bundle ID is `tech.truverion.id.rec.ios`.

[Download the Truverion ID Scan iOS SDK](https://drive.google.com/file/d/1dR_9QuA1E8-aUft6_o-AmQ70rBzBMFx_/view?usp=sharing) · [Developer documentation](https://docs.truverion.tech)

[Setup](#run-on-an-iphone) · [Walkthrough](#sample-application-walkthrough) · [Try the demo](#try-the-demo)

## Sample application walkthrough

![Four iPhone screens showing the home screen, passport card capture, driver license capture, and scan results.](docs/Truverion-ID-Scan-iOS-Branded-Walkthrough.webp)

## Requirements

- A Mac with Xcode and an Apple development team for device signing.
- A physical iPhone with Developer Mode enabled.
- The matching iOS SDK frameworks and a license for `tech.truverion.id.rec.ios`.

## Run on an iPhone

1. Copy your iOS `idsdk.framework` and `TTVOCRCore.framework` beside `TruverionIDScan.xcodeproj`. The project already links and embeds both frameworks.
2. Add your SDK license for `tech.truverion.id.rec.ios` to a local `license.txt` beside the Xcode project.
3. Open `TruverionIDScan.xcodeproj`. In **IDCardRecognition → Signing & Capabilities**, select your development team and enable automatic signing.
4. Select your connected iPhone and press **⌘R**. When **SDK ready** appears, choose **Open Camera** or **Choose a photo**.

## Try the demo

1. Wait for **SDK ready**, then tap **Open Camera** or **Choose a photo**.
2. For camera capture, fit the document within the guide and hold it steady while the app reads it.
3. Review the document image, portrait, and extracted fields.
