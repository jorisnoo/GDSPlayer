import Foundation
import Aptabase

enum Analytics {
    private static var initialized = false

    private static var isEnabled: Bool {
        #if APP_STORE
        initialized && PreferencesManager.shared.shareAnalytics
        #else
        initialized
        #endif
    }

    private static var distribution: String {
        #if APP_STORE
        "app_store"
        #else
        "direct"
        #endif
    }

    private static let hasTrackedInstallKey = "AnalyticsHasTrackedInstall"

    private static var isFirstLaunch: Bool {
        !UserDefaults.standard.bool(forKey: hasTrackedInstallKey)
    }

    static func initialize() {
        #if APP_STORE
        guard PreferencesManager.shared.shareAnalytics else { return }
        #endif
        guard !initialized,
              let appKey = Bundle.main.infoDictionary?["AptabaseAppKey"] as? String,
              !appKey.isEmpty
        else { return }

        let host = Bundle.main.infoDictionary?["AptabaseHost"] as? String
        let options = InitOptions(host: host)
        Aptabase.shared.initialize(appKey: appKey, with: options)
        initialized = true
    }

    static func appOpened() {
        guard isEnabled else { return }
        if isFirstLaunch {
            track("installed")
            UserDefaults.standard.set(true, forKey: hasTrackedInstallKey)
        }

        track("app_opened")
    }

    /// Tracks the close and waits up to two seconds for pending events to be sent.
    static func appClosed() async {
        guard isEnabled else { return }
        track("app_closed")

        // trackEvent queues the event in a background task, so let it land before flushing.
        try? await Task.sleep(for: .milliseconds(100))
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await Aptabase.shared.flush() }
            group.addTask { try? await Task.sleep(for: .seconds(2)) }
            await group.next()
            group.cancelAll()
        }
    }

    static func playbackStarted() {
        track("playback_started")
    }

    static func playbackStopped() {
        track("playback_stopped")
    }

    static func heartbeat() {
        track("heartbeat")
    }

    static func outboundLinkClick(url: String) {
        #if APP_STORE
        // Search terms and song IDs can occur in both the path and the query.
        guard let host = URL(string: url)?.host else { return }
        track("outbound_link_click", props: ["host": host])
        #else
        track("outbound_link_click", props: ["url": url])
        #endif
    }

    /// Reports a handled error. Only the error's domain and code are sent, never its
    /// message, which can contain file names or other user content. Cancellations
    /// are skipped.
    static func trackError(_ error: Error) {
        guard isEnabled, !(error is CancellationError) else { return }
        let nsError = error as NSError
        if nsError.domain == NSCocoaErrorDomain && nsError.code == NSUserCancelledError { return }
        if nsError.domain == NSURLErrorDomain && nsError.code == NSURLErrorCancelled { return }
        Aptabase.shared.trackError(NSError(domain: nsError.domain, code: nsError.code))
    }

    private static func track(_ event: String, props: [String: Value] = [:]) {
        guard isEnabled else { return }
        var allProps = props
        allProps["distribution"] = distribution

        Aptabase.shared.trackEvent(event, with: allProps)
    }
}
