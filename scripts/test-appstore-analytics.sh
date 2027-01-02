#!/bin/bash
# Exercise the store code against an in-memory Aptabase recorder. No network or app settings.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cat > "$tmp/Aptabase.swift" <<'SWIFT'
import Foundation

public typealias Value = String
public struct InitOptions { public init(host: String?) {} }
public final class Aptabase {
    public static let shared = Aptabase()
    public private(set) var starts = 0
    public private(set) var events = [[String: String]]()
    public private(set) var errors = [NSError]()
    public private(set) var flushes = 0

    public func initialize(appKey: String, with options: InitOptions) { starts += 1 }
    public func trackEvent(_ name: String, with properties: [String: Value]) { events.append(properties) }
    public func trackError(_ error: NSError) { errors.append(error) }
    public func flush() async { flushes += 1 }
}
SWIFT
swiftc -emit-module -emit-object -parse-as-library -module-name Aptabase "$tmp/Aptabase.swift" -o "$tmp/Aptabase.o"

cat > "$tmp/Check.swift" <<'SWIFT'
import Foundation
import Aptabase

@main struct Check {
    @MainActor static func main() async {
        let preferences = PreferencesManager.shared
        let recorder = Aptabase.shared
        let error = NSError(domain: "example", code: 1, userInfo: [NSLocalizedDescriptionKey: "private"])
        let url = "https://open.spotify.com/search/artist%20track?term=private"
        func exercise() async {
            Analytics.initialize()
            Analytics.appOpened()
            Analytics.playbackStarted()
            Analytics.outboundLinkClick(url: url)
            Analytics.trackError(error)
            await Analytics.appClosed()
        }

        await exercise()
        precondition(recorder.starts == 0 && recorder.events.isEmpty && recorder.errors.isEmpty && recorder.flushes == 0)

        preferences.shareAnalytics = true
        Analytics.initialize()
        Analytics.outboundLinkClick(url: url)
        Analytics.trackError(error)
        precondition(recorder.events == [["distribution": "app_store", "host": "open.spotify.com"]])
        precondition(recorder.errors.count == 1 && recorder.errors[0].userInfo.isEmpty)

        preferences.shareAnalytics = false
        await exercise()
        precondition(recorder.events.count == 1 && recorder.errors.count == 1 && recorder.flushes == 0)
        preferences.shareAnalytics = true
        Analytics.initialize()
        Analytics.heartbeat()
        precondition(recorder.starts == 1 && recorder.events.count == 2)
        UserDefaults.standard.removePersistentDomain(forName: Bundle.main.bundleIdentifier!)
        print("App Store analytics consent and redaction passed.")
    }
}
SWIFT
cat > "$tmp/Info.plist" <<PLIST
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>test.gds.$(uuidgen)</string>
<key>AptabaseAppKey</key><string>offline</string>
</dict></plist>
PLIST
swiftc -parse-as-library -default-isolation MainActor -D APP_STORE -I "$tmp" \
    "$tmp/Check.swift" "$tmp/Aptabase.o" GDSPlayer/Services/{Analytics,PreferencesManager}.swift \
    GDSPlayer/Models/MusicService.swift -Xlinker -sectcreate -Xlinker __TEXT -Xlinker __info_plist \
    -Xlinker "$tmp/Info.plist" -o "$tmp/Check"
"$tmp/Check"
