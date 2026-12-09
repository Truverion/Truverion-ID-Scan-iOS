<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/truverion-logo-dark.svg">
  <img src="assets/truverion-logo.svg" alt="Truverion" width="240">
</picture>

# ID Document Recognition for iOS

Use ID Scan to read a supported identity document with the iPhone camera or photo library. Review the document image, portrait, and extracted fields after capture.

[![Download the Truverion SDK](https://img.shields.io/static/v1?label=&message=Download%20SDK&color=126C59&logo=apple&style=flat-square&logoColor=white&labelColor=233A35)](https://drive.google.com/file/d/1dR_9QuA1E8-aUft6_o-AmQ70rBzBMFx_/view?usp=sharing) [![GitBook sample guide](https://img.shields.io/static/v1?label=&message=GitBook%20sample%20guide&color=233A35&logo=gitbook&style=flat-square&logoColor=white&labelColor=233A35)](https://docs.truverion.tech/id-documents/id-document-recognition-sdk/mobile/ios/sample-application)

[Requirements](#requirements) · [Setup](#setup) · [Sample application](#sample-application) · [Troubleshooting](#troubleshooting) · [Contact & Support](#contact--support)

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

For SDK integration, demo access, or licensing, see the [GitBook support guide](https://docs.truverion.tech/resources-and-support/contact-and-support) or contact Truverion directly.

[![Email contact@truverion.tech](https://img.shields.io/static/v1?label=Email&message=contact%40truverion.tech&color=126C59&logo=maildotru&style=flat-square&logoColor=white&labelColor=233A35)](mailto:contact@truverion.tech) [![Telegram @truverion](https://img.shields.io/static/v1?label=Telegram&message=%40truverion&color=167DA5&logo=telegram&style=flat-square&logoColor=white&labelColor=233A35)](https://t.me/truverion) [![WhatsApp +1 (706) 254-1372](https://img.shields.io/static/v1?label=WhatsApp&message=%2B1%20(706)%20254-1372&color=167649&logo=whatsapp&style=flat-square&logoColor=white&labelColor=233A35)](https://wa.me/17062541372)

**Website & social links**

[![Truverion website](https://img.shields.io/static/v1?label=&message=Website&color=126C59&logo=googlechrome&style=flat-square&logoColor=white&labelColor=233A35)](https://truverion.tech) [![Truverion on LinkedIn](https://img.shields.io/static/v1?label=&message=LinkedIn&color=0A66C2&logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCI%2BPHBhdGggZmlsbD0id2hpdGUiIGQ9Ik00IDhoNHYxM0g0ek0xMCA4aDR2MmMxLTIgNy00IDcgNHY3aC00di03YzAtMy0zLTMtMyAwdjdoLTR6Ii8%2BPGNpcmNsZSBmaWxsPSJ3aGl0ZSIgY3g9IjYiIGN5PSI0IiByPSIyIi8%2BPC9zdmc%2B&style=flat-square&logoColor=white&labelColor=233A35)](https://www.linkedin.com/company/truverion) [![Truverion on Facebook](https://img.shields.io/static/v1?label=&message=Facebook&color=0866FF&logo=facebook&style=flat-square&logoColor=white&labelColor=233A35)](https://www.facebook.com/share/1FbpXN8z6x/) [![Truverion on X](https://img.shields.io/static/v1?label=&message=X&color=24292F&logo=x&style=flat-square&logoColor=white&labelColor=233A35)](https://x.com/Truverion)
