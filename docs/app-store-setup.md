# GDS.FM · Mac App Store setup

Local first submission · [Listing and review notes](app-store-submission.md) · [Screenshots](screenshots/app-store-images/mac) · [Support](support.md) · [Privacy](privacy.md)

## App record

The App Store Connect lookup on 1 January 2027 found no GDS.FM app or registered identifier for this bundle on the Noordermeer team. Name availability is unconfirmed. These are proposed entries for [a new app](https://developer.apple.com/help/app-store-connect/create-an-app-record/add-a-new-app/).

| Field | Value |
| --- | --- |
| Platform | macOS only, macOS 15 or later, Apple silicon and Intel |
| Developer | Noordermeer GmbH, team `T84UJ8Z67C` |
| Name | GDS.FM |
| Primary language | English (UK), `en-GB` |
| Bundle ID | `ch.noordermeer.GDSPlayer`, the existing Mac app identifier |
| SKU | `gds-fm-001` |
| Category | Music |
| Version | `1.0.0` · local build `1`. Increment the build for each new upload. |
| Copyright | 2027 Noordermeer GmbH |
| Price and licence | Free, Apple standard licence. No in-app purchases. |
| Availability | Public in territories covered by the station’s permission. Confirm the territory list, agreements and trader status. |
| Release | Manual after approval |
| Sign-in | None. No review credentials. |
| Review contact | Joris Noordermeer · contact@noordermeer.ch · add the monitored review phone number privately in App Store Connect. |
| Encryption | Uses system networking and HTTPS. `ITSAppUsesNonExemptEncryption` is false. Reassess if custom encryption is added. |

Use the six [listing fields](app-store-submission.md). Leave What’s New blank for the first version. No preview video, routing file, Game Center or pre-order. The build supplies the existing icon. See [Apple’s version fields](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/).

## Public pages

Both URLs returned 404 before publication. Publish the two local documents and check the links signed out before entering them. The app also bundles the policy so it can be read offline.

| Field | Proposed URL |
| --- | --- |
| Support | https://github.com/jorisnoo/GDSPlayer/blob/main/docs/support.md |
| Privacy policy | https://github.com/jorisnoo/GDSPlayer/blob/main/docs/privacy.md |
| Marketing and privacy choices | Leave blank. The reporting switch is inside Settings. |

## Rights and age rating

- The publisher confirmed permission for the name, artwork and live stream. Choose the third-party content answer indicating that the app has rights. Keep written confirmation available for [App Review](https://developer.apple.com/app-store/review/guidelines/#intellectual-property), including the station contact, publisher, territories and any expiry. Attach it privately if available.
- The optional [membership page](https://gds.fm/member) supports the station and offers event benefits. Check that it still grants no digital entitlement in the app.
- The player has no chat, public posting, built-in browser, ad placements, gambling, loot boxes, age checks or parental controls. Leave Made for Kids off. The live station selects the music. Check the frequency of explicit language, mature themes, sexual references, drugs and alcohol across music and live shows with the station before completing [Apple’s questionnaire](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/). Don’t infer a rating from the controls alone.
- Test the entire menu with VoiceOver and the keyboard before claiming accessibility support.

## App Privacy

Reporting is optional and off by default. Disclose it even when optional. Answer **Yes** to collection and **No** to tracking. The privacy manifest covers these proposed answers.

| Data type | Purpose | Linked to the user | Tracking |
| --- | --- | --- | --- |
| Usage Data → Product Interaction | Analytics | No | No |
| Location → Coarse Location | Analytics | No | No |
| Diagnostics → Other Diagnostic Data | App Functionality | No | No |

Aptabase can infer a region from a request. The SDK includes a temporary session number, software versions, device model and language. Handled errors include a code, domain and stack trace. Link reporting sends just the host. See [Aptabase’s disclosures](https://aptabase.com/docs/apple-app-privacy).

Before publishing the answers, confirm what the noordermeer.ch proxy, station and Apple lookup service retain beyond serving the request. In particular, check IP logs and any retained song searches against [Apple’s definition of collection](https://developer.apple.com/app-store/app-privacy-details/). Verify retention, processor terms and the support contact. Update the policy and answers together if practices differ. The policy here applies to the store build only.

## Screenshots

Upload the three [2880 × 1800 PNGs](screenshots/app-store-images/mac) in filename order. They show playback, track lookup in dark mode and click settings. The [native menu captures](screenshots/app-store/mac) use the App Store menu code with a sample show and track from the existing README screenshot. The artwork is separate from the UI. Run `swift scripts/app-store-images.swift` from the repository root to compose the gallery again. See [Apple’s Mac screenshot sizes](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/).

## Build and review checks

1. Follow the [store archive instructions](../BUILD.md#building-for-app-store). The local archive is signed for development. The initial export was blocked by a missing Mac Installer Distribution certificate and Mac App Store profile for `ch.noordermeer.GDSPlayer`. Register the identifier and configure distribution signing when ready to go online.
2. Check the public pages, create the app record, then validate the signed build in Organizer. Check the version, bundle ID and build number before any upload. Keep the GitHub release and Homebrew flow separate.
3. Test a clean installation on macOS 15 and on current macOS. Verify automatic playback, pause and return to live, system media controls, metadata updates with the menu open, each music service and loss and recovery of connectivity. Check that a manual pause survives reconnection.
4. Open the menu by Control-click and by keyboard. Check both click modes, icon choices, offline policy, reporting on and off across launches, and Quit. Check there is no updater. Test replacement of a direct-download installation separately because it shares the bundle ID.
5. Select the processed Mac build and review the screenshots, content answers and contact information. Keep the release manual. App Review submission and publication are separate actions.
