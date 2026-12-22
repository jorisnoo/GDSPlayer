# Builds the app, which has no tests yet. Werkstatt runs this before it opens a pull request.
verify:
    xcodebuild build -project GDSPlayer.xcodeproj -scheme GDSPlayer -configuration Debug \
        -destination 'platform=macOS' -derivedDataPath DerivedData \
        -onlyUsePackageVersionsFromResolvedFile CODE_SIGNING_ALLOWED=NO
