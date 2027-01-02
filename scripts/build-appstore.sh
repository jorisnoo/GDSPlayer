#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
usage() {
    echo "Usage: $0 --version X.Y.Z [--build N] [--archive-only] [--clean]"
}

version=
build=1
archive_only=false
clean=false
while [[ $# -gt 0 ]]; do
    case "$1" in
        --version|--build)
            if [[ $# -lt 2 ]]; then usage >&2; exit 1; fi
            if [[ $1 == --version ]]; then version=$2; else build=$2; fi
            shift
            ;;
        --archive-only) archive_only=true ;;
        --clean) clean=true ;;
        --help) usage; exit 0 ;;
        *) usage >&2; exit 1 ;;
    esac
    shift
done
if ! [[ $version =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ && $build =~ ^[1-9][0-9]*$ ]]; then
    usage >&2
    exit 1
fi

# Keep the store archive separate from the Developer ID archive and installers.
output="$PWD/build/app-store/$version-$build"
archive="$output/GDS.FM.xcarchive"
if $clean; then
    rm -rf "$output"
fi
mkdir -p "$output"

xcodebuild archive -project GDSPlayer.xcodeproj -scheme GDSPlayer \
    -configuration 'AppStore Release' -destination 'generic/platform=macOS' \
    -derivedDataPath "$PWD/DerivedData" -onlyUsePackageVersionsFromResolvedFile \
    -archivePath "$archive" MARKETING_VERSION="$version" CURRENT_PROJECT_VERSION="$build"

echo "Local archive: $archive"
if $archive_only; then
    exit 0
fi

# Use Apple's rsync for both sides of Xcode's export. Never upload from this script.
PATH=/usr/bin:/bin:/usr/sbin:/sbin xcodebuild -exportArchive \
    -archivePath "$archive" -exportOptionsPlist scripts/ExportOptions-AppStore.plist \
    -exportPath "$output/export"
pkgutil --check-signature "$output/export/GDS.FM.pkg"
