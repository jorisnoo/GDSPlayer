# Builds the app, which has no tests yet. Werkstatt runs this before it opens a pull request.
verify:
    xcodebuild build -project GDSPlayer.xcodeproj -scheme GDSPlayer -configuration Debug \
        -destination 'platform=macOS' -derivedDataPath DerivedData \
        -onlyUsePackageVersionsFromResolvedFile CODE_SIGNING_ALLOWED=NO

# Refresh compatible Swift packages, verify changes and commit only the lockfile.
update:
    #!/bin/bash
    set -euo pipefail
    project=GDSPlayer.xcodeproj
    if ! grep -q 'isa = XCRemoteSwiftPackageReference;' "$project/project.pbxproj"; then
        echo "No Swift packages to update."
        exit 0
    fi
    lock="$project/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
    git ls-files --error-unmatch -- "$lock" >/dev/null
    require_clean_pins() {
        if ! git diff --quiet -- "$lock" || ! git diff --cached --quiet -- "$lock"; then
            echo "Commit your package changes first." >&2
            exit 1
        fi
    }
    require_clean_pins
    # Resolve without existing pins or checkouts, leaving the real project intact.
    scratch=$(mktemp -d)
    trap 'rm -rf "$scratch"' EXIT
    mkdir "$scratch/$project"
    cp "$project/project.pbxproj" "$scratch/$project/"
    xcodebuild -resolvePackageDependencies -project "$scratch/$project" -scheme GDSPlayer \
        -derivedDataPath "$scratch/build"
    if cmp -s "$lock" "$scratch/$lock"; then
        echo "Swift packages are current."
        exit 0
    fi
    require_clean_pins
    cp "$lock" "$scratch/original"
    trap 'cp "$scratch/original" "$lock"; rm -rf "$scratch"' EXIT
    cp "$scratch/$lock" "$lock"
    just verify
    cmp "$lock" "$scratch/$lock"
    trap 'rm -rf "$scratch"' EXIT
    git_command=(git)
    if [[ $(scutil --get LocalHostName) == Jorges-Mac-Mini ]]; then git_command=(as-duskpilot git); fi
    "${git_command[@]}" commit -m "chore(deps): update Swift packages" -- "$lock"
