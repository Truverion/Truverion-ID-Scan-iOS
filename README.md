# Truverion ID Scan for iOS

ID Scan recognizes identity documents from the camera or photo library and shows the document and extracted fields. The bundle ID is `tech.truverion.id.rec.ios`.

[⬇️ Download Truverion ID Scan SDK for iOS](https://drive.google.com/file/d/1z9diLKEaLR6q8upcNF0goNrf3GOZl3AF/view?usp=sharing) · [📚 Developer documentation](https://docs.truverion.tech)

## Demo walkthrough

![Truverion ID Scan for iOS showing the home screen, camera scan, scan result, and extracted fields](assets/Truverion-id-scan-ios-sample-walkthrough.webp)

## Run on an iPhone

1. Copy your iOS `idsdk.framework` and `TTVOCRCore.framework` beside `TruverionIDScan.xcodeproj`. The project already links and embeds both frameworks.
2. Add your SDK license for `tech.truverion.id.rec.ios` to the included empty `license.txt`.
3. Open `TruverionIDScan.xcodeproj`. In **IDCardRecognition → Signing & Capabilities**, select your development team and enable automatic signing.
4. Select your connected iPhone and press **⌘R**. When **SDK ready** appears, choose **Open Camera** or **Choose a photo**.

[Truverion documentation](https://docs.truverion.tech)
