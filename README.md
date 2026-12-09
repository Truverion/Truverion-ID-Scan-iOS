<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/truverion-logo-dark.svg">
  <img src="assets/truverion-logo.svg" alt="Truverion" width="240">
</picture>

# ID Document Recognition for iOS

Use ID Scan to read a supported identity document with the iPhone camera or photo library. Review the document image, portrait, and extracted fields after capture.

<p>
  <a href="https://drive.google.com/file/d/1dR_9QuA1E8-aUft6_o-AmQ70rBzBMFx_/view?usp=sharing"><img src="https://img.shields.io/static/v1?label=&amp;message=Download%20SDK&amp;color=22564B&amp;logo=apple&amp;style=for-the-badge&amp;logoColor=white&amp;labelColor=22564B" alt="Download the Truverion SDK"></a>
  &nbsp;&nbsp;
  <a href="https://docs.truverion.tech/id-documents/id-document-recognition-sdk/mobile/ios/sample-application"><img src="https://img.shields.io/static/v1?label=&amp;message=GitBook%20sample%20guide&amp;color=22564B&amp;logo=gitbook&amp;style=for-the-badge&amp;logoColor=white&amp;labelColor=22564B" alt="GitBook sample guide"></a>
</p>

[Features](#features) · [Requirements](#requirements) · [Setup](#setup) · [Sample application](#sample-application) · [Troubleshooting](#troubleshooting) · [Support](#contact--support)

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

1. Download the SDK. Place `idsdk.framework` and `TTVOCRCore.framework` beside `TruverionIDScan.xcodeproj`.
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

For SDK access, licensing, or integration help, contact Truverion directly.

<p>
  <img src="assets/contact/email.svg" width="17" height="17" alt="">&nbsp; <a href="mailto:contact@truverion.tech">contact@truverion.tech</a>&nbsp; <sub>Email</sub><br>
  <img src="assets/contact/telegram.svg" width="17" height="17" alt="">&nbsp; <a href="https://t.me/truverion">@truverion</a>&nbsp; <sub>Telegram</sub><br>
  <img src="assets/contact/whatsapp.svg" width="17" height="17" alt="">&nbsp; <a href="https://wa.me/17062541372">+1 (706) 254-1372</a>&nbsp; <sub>WhatsApp</sub>
</p>

[Support request guide](https://docs.truverion.tech/resources-and-support/contact-and-support)

### Follow Truverion

<p>
  <img src="assets/contact/website.svg" width="17" height="17" alt="">&nbsp; <a href="https://truverion.tech">Website</a>
  &emsp;
  <img src="assets/contact/linkedin.svg" width="17" height="17" alt="">&nbsp; <a href="https://www.linkedin.com/company/truverion">LinkedIn</a>
  &emsp;
  <img src="assets/contact/facebook.svg" width="17" height="17" alt="">&nbsp; <a href="https://www.facebook.com/share/1FbpXN8z6x/">Facebook</a>
  &emsp;
  <img src="assets/contact/x.svg" width="17" height="17" alt="">&nbsp; <a href="https://x.com/Truverion">X</a>
</p>
