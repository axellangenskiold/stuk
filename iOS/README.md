# STUK iOS installation

`STUK-Axel.ipa` packages the native SwiftUI iPhone device build from 17 December 2026, version 1.1 (2). It includes the current profile settings, editable cards, and GCP access gate. SHA-256 is in `SHA256.txt`.

The packaged iOS profile defaults to **Axel Langenskiöld**, `axel@langenskiold.se`, initials `AL`, and the existing Axel personal number in `Shared.swift`. The selected card images contain Axel's details directly. The Android APK is a separate build configured for Rurik Hagman.

The current Xcode source saves profile settings as you edit, updates the profile screen immediately, and restores saved values on launch. **Is host** defaults to on and displays the host identity from `Shared.hostName` and `Shared.hostPersonNbr`. Turn it off to display the saved profile values. Both modes draw the details on duplicate card artwork using Poppins Medium and share the same alignment settings. Automatic alignment follows the printed text's leading edge. Turn automatic alignment off to position the text manually: Malmö uses the first padding, and the nation and Studentlund cards use the second.

Code defaults live in `Shared.swift`; saved settings take precedence. Editable artwork is stored in `stuk/Assets.xcassets/{malmocard,nationcard,studentlundcard}_editable.imageset/card.png`. These duplicates were made with the built-in imagegen tool using the prompt: “Remove only the printed personal name and personal identity number, filling those locations with the surrounding background; preserve all remaining artwork, text, dates, orientation and framing.”

Cards open on the name side and reset to it when selecting or swiping to another card. The moving background says **STUK** without the domain suffix, using lettering matched to the original logo.

Every new installation automatically registers enabled in Firebase project `stuk-f94a0`. A successful server check is required before opening and after returning to the foreground. Access is checked every 30 seconds, with live disable updates on iOS. An internet connection is required. See [remote access controls](../backend/README.md) to disable or enable installations. The installation ID appears in Settings and on the blocked screen. Firestore also shows the name entered in settings, updated after edits even while host mode is enabled.

## Xcode

1. Connect and unlock the iPhone.
2. Open `../stuk.xcodeproj`, select scheme `stuk`, and select the connected iPhone as the run destination.
3. Under target `stuk` → Signing & Capabilities, use automatic signing and Axel's team (`7WN3ACZRL9`). This matches the app already installed on Axel's iPhone.
4. Press Command-R to build, install, and launch.

See [Apple's device-run guide](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices).

## AltServer on Mac

1. Open AltServer, connect the iPhone by USB, and unlock it.
2. Hold Option while clicking the AltServer menu-bar icon.
3. Choose **Sideload .ipa…**, select the iPhone if prompted, and select `STUK-Axel.ipa`.
4. Enter your Apple Account details into AltServer when prompted and approve the device trust prompts if requested.

AltServer re-signs the IPA for the selected account/device. The account used for signing does not change the packaged profile defaults or the image contents. Signing with a different team from an existing installation may prevent an in-place update.

See [AltServer's direct IPA sideloading instructions](https://faq.altstore.io/release-notes/altserver).

## Refreshing

With a free Apple Personal Team, provisioning lasts seven days. Xcode installations can be renewed by rebuilding and running again. Direct AltServer installations require re-sideloading; AltStore Classic plus AltServer supports background/manual app refreshes. AltServer must be reachable over USB or the same Wi-Fi for the standard local refresh workflow.

The IPA contains development provisioning; AltServer replaces it when it re-signs for installation. Rebuild with Xcode or re-sign with AltServer when the provisioning expires.

Sources: [Apple Personal Team limits](https://developer.apple.com/help/account/basics/about-your-developer-account), [AltStore refreshing](https://faq.altstore.io/altstore-classic/your-altstore), [AltServer connection requirements](https://faq.altstore.io/altstore-classic/altserver).
