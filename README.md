<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/truverion-logo-dark.svg">
  <img src="assets/truverion-logo.svg" alt="Truverion" width="240">
</picture>

# ID Document Recognition for iOS

Use ID Scan to read a supported identity document with the iPhone camera or photo library. Review the document image, portrait, and extracted fields after capture.

[GitBook sample guide](https://docs.truverion.tech/id-documents/id-document-recognition-sdk/mobile/ios/sample-application)

[Features](#features) · [Requirements](#requirements) · [Setup](#setup) · [Sample application](#sample-application) · [Troubleshooting](#troubleshooting) · [Support](#contact--support)

## Download the demo

[Truverion-ID-Scan-iOS.zip](https://drive.google.com/file/d/1lMDivrVBnEToDvUe79f5wbYC_ob0KApq/view?usp=sharing)

## Features

- Scan identity documents with the camera or photo library.
- Review the document and portrait.
- Inspect extracted fields.

## Requirements

| Item | Required for this sample |
| --- | --- |
| Build tools | Xcode and an Apple development team for device signing |
| Test device | Physical iPhone with Developer Mode enabled. The Xcode app target is set to iOS 13.0. |
| Bundle ID | `tech.truverion.id.rec.ios` |
| SDK and license | Use the SDK package for this sample and a license issued for the ID above. |

## Setup

### Get the source

```bash
git clone https://github.com/Truverion/Truverion-ID-Scan-iOS.git
cd Truverion-ID-Scan-iOS
```

### Install the SDK and run in Xcode

1. Place `idsdk.framework` and `TTVOCRCore.framework` beside `TruverionIDScan.xcodeproj`.
2. Create `license.txt` beside the Xcode project and add a license issued for `tech.truverion.id.rec.ios`.
3. Open `TruverionIDScan.xcodeproj`. In the **IDCardRecognition** app target, choose your development team under **Signing & Capabilities** and enable automatic signing.
4. Select your connected iPhone, run with **⌘R**, and allow camera access when prompted.

## Sample application

Launch the app and wait for **SDK ready** before starting the workflow.

| Workflow | Start here | What to look for |
| --- | --- | --- |
| Scan with the camera | **Open Camera** | Fit the document inside the guide and hold steady while it is read. |
| Scan a photo | **Choose a Photo** | Select a clear image of the document. |
| Review results | **Scan Result** | Check the document preview, portrait, and extracted fields. |

### Walkthrough

![Home, passport card capture, driver license capture, and scan results](docs/Truverion-ID-Scan-iOS-Branded-Walkthrough.webp)

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| Xcode cannot find an SDK framework | Verify the framework names and location beside `TruverionIDScan.xcodeproj`. |
| Xcode cannot sign or install the app | Check the selected development team, device connection, and Developer Mode. |
| SDK activation fails | Check the license file location and confirm the license was issued for `tech.truverion.id.rec.ios`. |

## Next steps

- [Read the GitBook sample guide](https://docs.truverion.tech/id-documents/id-document-recognition-sdk/mobile/ios/sample-application) for the platform walkthrough.
- [Check platform compatibility](https://docs.truverion.tech/get-started/platform-compatibility) before integrating the SDK.
- Explore the companion demo in [ID Recognition for Android](https://github.com/Truverion/Truverion-ID-Recognition-Android).

## Contact & Support

### 📘 Truverion Product Documentation

<p>
  <a href="https://docs.truverion.tech/id-documents/id-document-recognition-sdk/mobile/ios/sample-application"><img src="assets/readme/product-documentation.svg" width="64" height="64" alt="Open the Truverion GitBook sample guide"></a>
</p>

### 🌐 Visit [Truverion](https://truverion.tech)

<p>
  <a href="https://truverion.tech"><img src="assets/contact/website-circle.svg" width="32" height="32" alt="Truverion Website"></a>
  &ensp;
  <a href="https://www.linkedin.com/company/truverion"><img src="assets/contact/linkedin-circle.svg" width="32" height="32" alt="Truverion LinkedIn"></a>
  &ensp;
  <a href="https://www.facebook.com/share/1FbpXN8z6x/"><img src="assets/contact/facebook-circle.svg" width="32" height="32" alt="Truverion Facebook"></a>
  &ensp;
  <a href="https://x.com/Truverion"><img src="assets/contact/x-circle.svg" width="32" height="32" alt="Truverion X"></a>
</p>

### ✉️ Contact us

Contact Truverion for SDK access, licensing, or deployment support.

<p>
  <a href="mailto:contact@truverion.tech"><img src="https://img.shields.io/static/v1?label=Email&amp;message=contact%40truverion.tech&amp;logo=maildotru&amp;style=flat&amp;labelColor=343840&amp;color=17658F&amp;logoColor=white" height="20" alt="Email: contact@truverion.tech"></a>
  &ensp;
  <a href="https://wa.me/17062541372"><img src="https://img.shields.io/static/v1?label=WhatsApp&amp;message=%2B1%20%28706%29%20254-1372&amp;logo=whatsapp&amp;style=flat&amp;labelColor=343840&amp;color=17658F&amp;logoColor=white" height="20" alt="WhatsApp: +1 (706) 254-1372"></a>
  &ensp;
  <a href="https://t.me/truverion"><img src="https://img.shields.io/static/v1?label=Telegram&amp;message=%40truverion&amp;logo=telegram&amp;style=flat&amp;labelColor=343840&amp;color=17658F&amp;logoColor=white" height="20" alt="Telegram: @truverion"></a>
</p>

[Support request guide](https://docs.truverion.tech/resources-and-support/contact-and-support)
