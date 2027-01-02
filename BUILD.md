# Build Guide for GDS.FM

This document explains how to build GDS.FM for different distribution channels.

## Overview

GDS.FM supports two distribution channels:

1. **GitHub Distribution** - Non-sandboxed with AppUpdater for silent auto-updates
2. **App Store Distribution** - Sandboxed without AppUpdater

## Build Configurations

The project has four build configurations:

| Configuration    | Purpose               | Sandbox | AppUpdater | Entitlements                    |
|------------------|-----------------------|---------|------------|---------------------------------|
| Debug            | GitHub development    | NO      | Yes        | GDSPlayer.entitlements          |
| Release          | GitHub production     | NO      | Yes        | GDSPlayer.entitlements          |
| AppStore Debug   | App Store development | YES     | No         | GDSPlayer-AppStore.entitlements |
| AppStore Release | App Store production  | YES     | No         | GDSPlayer-AppStore.entitlements |

## Prerequisites

### Required Tools

- Xcode 15 or later
- `create-dmg` for creating disk images:
  ```bash
  brew install create-dmg
  ```

### Code Signing Certificates

For GitHub distribution:
- **Developer ID Application** certificate for code signing
- **Developer ID Installer** certificate (optional, for PKG installers)

For App Store distribution:
- **Mac App Distribution** certificate
- **Mac Installer Distribution** certificate (for App Store submission)

### Notarization Setup

For local builds with notarisation, store your credentials in the keychain:

```bash
xcrun notarytool store-credentials "GDSPlayer" \
    --apple-id "your@email.com" \
    --team-id "T84UJ8Z67C" \
    --password "xxxx-xxxx-xxxx-xxxx"
```

## Building for GitHub Distribution

GitHub distribution builds are non-sandboxed and include AppUpdater for automatic silent updates.

### Local Build (No Notarization)

```bash
./scripts/build-release.sh
```

This creates:
- `build/GDSPlayer.xcarchive/` - Archive
- `build/export/GDS.FM.app` - Signed app bundle
- `build/GDS.FM-{version}.zip` - ZIP archive (for AppUpdater)
- `build/GDS.FM-{version}.dmg` - DMG installer (for manual downloads)

### Local Build with Notarization

Using keychain profile:
```bash
NOTARY_PROFILE="GDSPlayer" ./scripts/build-release.sh --notarise
```

Using environment variables:
```bash
APPLE_ID="dev@example.com" \
APPLE_APP_PASSWORD="xxxx-xxxx" \
APPLE_TEAM_ID="T84UJ8Z67C" \
./scripts/build-release.sh --notarise
```

### Clean Build with Custom Version

```bash
./scripts/build-release.sh --clean --notarise --version 1.2.3
```

### GitHub Actions Automated Build

GitHub Actions automatically builds and notarizes on tag push:

```bash
git tag 1.2.3
git push origin 1.2.3
```

The workflow:
1. Builds with `Release` configuration
2. Signs with Developer ID Application certificate
3. Notarizes both ZIP and DMG
4. Creates GitHub release
5. Uploads `GDS.FM-1.2.3.zip` and `GDS.FM-1.2.3.dmg`

## Building for App Store

App Store builds are sandboxed and exclude AppUpdater.

The shared GDSPlayer scheme runs Debug locally and archives AppStore Release in Organizer. The GitHub release script specifies Release explicitly. For the [Mac App Store draft](docs/app-store-setup.md), build a local archive with the locked remote packages and an explicit version and build number.

```sh
./scripts/build-appstore.sh --version 1.0.0 --build 1 --archive-only
./scripts/test-appstore-analytics.sh
```

The archive is at `build/app-store/1.0.0-1/GDS.FM.xcarchive`. It uses automatic signing with locally available identities. A development-signed archive still needs distribution signing. The script never registers identifiers, requests provisioning updates, uploads a build or creates a Git tag.

For a local package export, install the team's Mac App Store profile and distribution signing identities, then omit `--archive-only`. The result is `build/app-store/1.0.0-1/export/GDS.FM.pkg`. Open the archive in Organizer to validate it. Use a higher build number for each subsequent upload.

Keep any archives you need outside `build/` before running the direct distribution script with `--clean`. That script clears the entire build folder.

## AppUpdater Configuration

### Release Asset Naming

AppUpdater requires assets to be named exactly:

```
GDS.FM-{version}.zip
GDS.FM-{version}.dmg
```

The build scripts and GitHub Actions are configured to use the correct naming.

### Update Behavior

GitHub distribution builds use AppUpdater's shared `AppUpdateController`, just like Batzen, Harvie, and RealExporter:

1. Check on launch and approximately every 24 hours (macOS may defer background checks).
2. Download and validate silently, then persist the update.
3. Install on quit without relaunching.
4. Manual checks show “Restart Now” / “Install on Quit”, an up-to-date message, or an error.
5. “Restart and Update” validates and installs the saved update before cleaning up its files.

Debug builds do not check automatically. App Store builds exclude the integration.

The project uses `https://github.com/jorisnoo/AppUpdater.git`, starting at version `4.0.0` with an up-to-next-major requirement. Local and CI builds resolve the package from GitHub; no sibling checkout is required.

### Update Validation

AppUpdater validates:
- Assets are downloaded from GitHub releases only
- Signature integrity, nested code, and all architectures satisfy the installed app's designated requirement
- Version numbers (semantic versioning)

## Build Script Options

### build-release.sh

```bash
./scripts/build-release.sh [OPTIONS]

Options:
  --notarise               Build, sign, package AND notarise
  --clean                  Remove build artifacts before building
  --version X.Y.Z          Override version (default: from git tag)
  --configuration CONFIG   Build configuration (default: Release)
                          Options: Debug, Release, AppStore Debug, AppStore Release
  --help                   Show help message
```

### build-appstore.sh

```sh
./scripts/build-appstore.sh --version X.Y.Z [--build N] [--archive-only] [--clean]
```

Build defaults to 1. Cleaning removes only the selected store version and build. Use this script for store archives. The Developer ID script packages the direct download.

## Troubleshooting

### AppUpdater Not Finding Updates

Check these common issues:

1. **Asset naming** - Must be exactly `GDS.FM-{version}.zip`
2. **releasePrefix** - The shared controller uses `"GDS.FM"` in `GDSPlayerApp.swift`
3. **Version format** - Must use semantic versioning (X.Y.Z)
4. **GitHub URL** - Check the controller's `owner` and `repo` in `GDSPlayerApp.swift`
5. **Code signing** - Update must be signed with same Developer ID

### Notarization Fails

Common causes:
- Invalid credentials or expired app-specific password
- Certificate not in keychain
- App not properly code-signed
- Missing hardened runtime entitlements

Check notarization log:
```bash
xcrun notarytool log <submission-id> --keychain-profile "GDSPlayer"
```

### Sandbox Issues

If app doesn't work in sandbox:
- Check entitlements in `GDSPlayer-AppStore.entitlements`
- Verify network client entitlement is present
- Test with AppStore Debug configuration first

## Key Differences Between Distributions

| Aspect              | GitHub Distribution      | App Store Distribution          |
|---------------------|--------------------------|---------------------------------|
| Build Config        | Debug/Release            | AppStore Debug/Release          |
| Entitlements        | GDSPlayer.entitlements   | GDSPlayer-AppStore.entitlements |
| Sandbox             | NO                       | YES                             |
| APP_STORE Flag      | Not defined              | Defined                         |
| AppUpdater          | Compiled in, active      | Compiled out                    |
| Auto-updates        | Silent install every 24h | Not available                   |
| Code Signing        | Developer ID             | App Store                       |
| Distribution        | DMG + GitHub releases    | App Store only                  |
| "Check for Updates" | Menu item visible        | Menu item hidden                |

## Security Considerations

- AppUpdater validates code-signing identity
- Downloads only from authenticated GitHub releases
- Sandbox prevents App Store builds from self-updating
- Silent install only works for non-sandboxed builds
- All builds require proper code signing

## Release Checklist

### For GitHub Release

- [ ] Update version in git tag
- [ ] Update CHANGELOG.md
- [ ] Push tag to GitHub
- [ ] Wait for GitHub Actions to complete
- [ ] Verify assets named correctly (`GDS.FM-*.zip` and `GDS.FM-*.dmg`)
- [ ] Test auto-update on previous version
- [ ] Verify DMG works for manual installation

### For App Store Release

- [ ] Build with `./scripts/build-appstore.sh --version X.Y.Z --build N`
- [ ] Test in sandboxed environment
- [ ] Verify AppUpdater not present (`nm -g` output)
- [ ] Submit via Xcode Organizer
- [ ] Wait for App Store review
- [ ] Monitor crash reports and feedback

## Environment Variables

### For Notarization

```bash
# Option 1: Keychain profile (recommended for local builds)
NOTARY_PROFILE="GDSPlayer"

# Option 2: Direct credentials (used by CI)
APPLE_ID="dev@example.com"
APPLE_APP_PASSWORD="xxxx-xxxx-xxxx-xxxx"
APPLE_TEAM_ID="T84UJ8Z67C"
```

### For Code Signing

```bash
# Override certificate name
MACOS_CERTIFICATE_NAME="Developer ID Application: Your Name (TEAMID)"
```

## Additional Resources

- [Apple Notarization Guide](https://developer.apple.com/documentation/security/notarizing_macos_software_before_distribution)
- [App Sandbox Documentation](https://developer.apple.com/documentation/security/app_sandbox)
- [AppUpdater GitHub Repository](https://github.com/jorisnoo/AppUpdater)
- [Code Signing Guide](https://developer.apple.com/support/code-signing/)
