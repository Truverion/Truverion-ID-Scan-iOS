<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/truverion-logo-dark.svg">
  <img src="assets/truverion-logo.svg" alt="Truverion" width="240">
</picture>

# ID Document Recognition SDK for iOS

Truverion ID Document Recognition SDK for iOS provides on-device identity document scanning, ID card OCR and automated data extraction for mobile identity verification and eKYC applications.

Capture supported identity documents using the iPhone camera or select an existing image from the photo library. Extract identity information and review document and portrait previews with offline processing.

[ID Document Recognition SDK](https://truverion.tech/id-document-recognition-sdk/) · [Online Demo](https://truverion.tech/id-document-verification-lab/) · [Developer Documentation](https://docs.truverion.tech/id-documents/id-document-recognition-sdk)

## Download the demo

Demo downloads are available by request.

1. **[Request access](mailto:contact@truverion.tech?subject=Demo%20access%20request%20%E2%80%94%20Truverion-ID-Scan-iOS.zip).** Include the email address associated with the Google account you’ll use to download the demo.
2. **[Download Truverion-ID-Scan-iOS.zip](https://drive.google.com/file/d/1lMDivrVBnEToDvUe79f5wbYC_ob0KApq/view?usp=sharing).** Once access is granted, sign in with that account, extract the ZIP, and follow the [setup instructions](#setup).

[Platform guide](https://docs.truverion.tech/id-documents/id-document-recognition-sdk/mobile/ios/sample-application) · [Requirements](#requirements) · [Setup](#setup) · [Walkthrough](#walkthrough) · [Support](#contact--support)

## Features

- On-device ID document recognition for iOS
- ID card scanning and OCR
- Supported passport card and driver's license recognition
- Camera-based document capture
- Document scanning from the photo library
- Real-time document framing guidance
- Structured identity data extraction
- Document and portrait previews
- Offline document processing
- Swift and Xcode integration
- Bundle ID-based license activation

## Requirements

| Item | Required for this sample |
| --- | --- |
| Build tools | Xcode and an Apple development team for device signing |
| Test device | Physical iPhone with Developer Mode enabled. The Xcode app target is set to iOS 13.0. |
| Bundle ID | `tech.truverion.id.rec.ios` |
| SDK and license | Use the SDK package for this sample and a license issued for the ID above. |

## Setup

### Open the project

Use the extracted demo folder for the setup steps below.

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
- Compare OCR output with the [Linux ID Document Recognition demo](https://github.com/Truverion/Truverion-ID-Document-Recognition-Demo).
- For a separate check on how an ID was presented, see [ID Document Liveness Detection for Linux](https://github.com/Truverion/Truverion-ID-Document-Liveness-Detection-Demo).

## Licensing and Evaluation

The Truverion ID Document Recognition SDK for iOS is available for evaluation and commercial deployment.

- Perpetual commercial licensing
- One-time payment
- Unlimited document recognition within licensed deployments
- No per-document processing fees
- Bundle ID-based licensing

[View Pricing and Licensing](https://truverion.tech/pricing/) · [Request SDK Access](https://truverion.tech/contact-us/)

## Contact & Support

Contact us for SDK access, licensing, or help integrating this demo.

<p>
  <img src="https://api.iconify.design/material-symbols/mail-rounded.svg?color=%23526473" width="16" height="16" alt="Email"> : <a href="mailto:contact@truverion.tech">contact@truverion.tech</a><br>
  <img src="https://api.iconify.design/logos/whatsapp-icon.svg" width="16" height="16" alt="WhatsApp"> : <a href="https://wa.me/17062541372">+1 (706) 254-1372</a><br>
  <img src="https://api.iconify.design/logos/telegram.svg" width="16" height="16" alt="Telegram"> : <a href="https://t.me/truverion">@truverion</a>
</p>

[Demo documentation](https://docs.truverion.tech/id-documents/id-document-recognition-sdk/mobile/ios/sample-application) · [Support request guide](https://docs.truverion.tech/resources-and-support/contact-and-support)

<p>
  <a href="https://truverion.tech"><img src="https://raw.githubusercontent.com/Truverion/.github/75998e612f209fe737915818ab7ba93ee8af9c24/profile/assets/contact/truverion-mark.svg" width="24" height="24" alt="Truverion website"></a>
  &emsp;
  <a href="https://www.linkedin.com/company/truverion"><img src="https://api.iconify.design/devicon/linkedin.svg" width="24" height="24" alt="Truverion on LinkedIn"></a>
  &emsp;
  <a href="https://www.facebook.com/truverion"><img src="https://api.iconify.design/logos/facebook.svg" width="24" height="24" alt="Truverion on Facebook"></a>
  &emsp;
  <a href="https://x.com/Truverion"><img src="https://api.iconify.design/fa6-brands/square-x-twitter.svg" width="24" height="24" alt="Truverion on X"></a>
</p>
