# Truverion ID Scan for iOS

ID Scan recognizes identity documents from the camera or photo library and shows the document and extracted fields. The bundle ID is `tech.truverion.id.rec.ios`.

[Download the Truverion ID Scan iOS SDK](https://drive.google.com/file/d/1dR_9QuA1E8-aUft6_o-AmQ70rBzBMFx_/view?usp=sharing)

## Sample application walkthrough

![Four iPhone screens showing the home screen, passport card capture, driver license capture, and scan results.](docs/Truverion-ID-Scan-iOS-Branded-Walkthrough.webp)

## Run on an iPhone

1. Copy your iOS `idsdk.framework` and `TTVOCRCore.framework` beside `TruverionIDScan.xcodeproj`. The project already links and embeds both frameworks.
2. Add your SDK license for `tech.truverion.id.rec.ios` to the included empty `license.txt`.
3. Open `TruverionIDScan.xcodeproj`. In **IDCardRecognition → Signing & Capabilities**, select your development team and enable automatic signing.
4. Select your connected iPhone and press **⌘R**. When **SDK ready** appears, choose **Open Camera** or **Choose a photo**.

[Truverion documentation](https://docs.truverion.tech)
