<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/truverion-logo-dark.svg">
  <img src="assets/truverion-logo.svg" alt="Truverion" width="240">
</picture>

# ID Document Recognition for iOS

Use ID Scan to read a supported identity document with the iPhone camera or photo library. Review the document image, portrait, and extracted fields after capture.

## Download the demo

**[Truverion-ID-Scan-iOS.zip](https://drive.google.com/file/d/1lMDivrVBnEToDvUe79f5wbYC_ob0KApq/view?usp=sharing)**

Extract the ZIP and follow the setup steps below for iOS.

[Platform guide](https://docs.truverion.tech/id-documents/id-document-recognition-sdk/mobile/ios/sample-application) · [Requirements](#requirements) · [Setup](#setup) · [Walkthrough](#walkthrough) · [Support](#contact--support)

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

## Contact & Support

Contact us for SDK access, licensing, or help integrating this demo.

<img src="https://raw.githubusercontent.com/Truverion/Truverion-Face-Android-Demo/e74c1b44a332b7e7c030c1c26a53f0254d658169/assets/contact/email.svg" width="18" height="18" alt="">&nbsp; **Email** [contact@truverion.tech](mailto:contact@truverion.tech)  
<img src="https://raw.githubusercontent.com/Truverion/Truverion-Face-Android-Demo/e74c1b44a332b7e7c030c1c26a53f0254d658169/assets/contact/whatsapp.svg" width="18" height="18" alt="">&nbsp; **WhatsApp** [+1 (706) 254-1372](https://wa.me/17062541372)  
<img src="https://raw.githubusercontent.com/Truverion/Truverion-Face-Android-Demo/e74c1b44a332b7e7c030c1c26a53f0254d658169/assets/contact/telegram.svg" width="18" height="18" alt="">&nbsp; **Telegram** [@truverion](https://t.me/truverion)

[Demo documentation](https://docs.truverion.tech/id-documents/id-document-recognition-sdk/mobile/ios/sample-application) · [Support request guide](https://docs.truverion.tech/resources-and-support/contact-and-support)

<img src="https://raw.githubusercontent.com/Truverion/Truverion-Face-Android-Demo/e74c1b44a332b7e7c030c1c26a53f0254d658169/assets/contact/website.svg" width="18" height="18" alt="">&nbsp; [Website](https://truverion.tech) · <img src="https://raw.githubusercontent.com/Truverion/Truverion-Face-Android-Demo/e74c1b44a332b7e7c030c1c26a53f0254d658169/assets/contact/linkedin.svg" width="18" height="18" alt="">&nbsp; [LinkedIn](https://www.linkedin.com/company/truverion) · <img src="https://raw.githubusercontent.com/Truverion/Truverion-Face-Android-Demo/e74c1b44a332b7e7c030c1c26a53f0254d658169/assets/contact/facebook.svg" width="18" height="18" alt="">&nbsp; [Facebook](https://www.facebook.com/share/1FbpXN8z6x/) · <img src="https://raw.githubusercontent.com/Truverion/Truverion-Face-Android-Demo/e74c1b44a332b7e7c030c1c26a53f0254d658169/assets/contact/x.svg" width="18" height="18" alt="">&nbsp; [X](https://x.com/Truverion)
