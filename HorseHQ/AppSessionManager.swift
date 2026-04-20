import Combine
import SwiftUI

struct AdPolicy {
    static let bannerDelay: TimeInterval = 30
    static let minSessionForInterstitial: TimeInterval = 60
    static let minInterstitialGap: TimeInterval = 150

    let onboardingCompleted: Bool

    func allowsBanner(sessionDuration: TimeInterval) -> Bool {
        onboardingCompleted && sessionDuration >= Self.bannerDelay
    }

    func allowsInterstitial(
        sessionDuration: TimeInterval,
        isReturningUser: Bool,
        lastInterstitialAt: Date?,
        now: Date = .now
    ) -> Bool {
        guard onboardingCompleted else { return false }
        guard isReturningUser else { return false }
        guard sessionDuration >= Self.minSessionForInterstitial else { return false }

        guard let lastInterstitialAt else { return true }
        return now.timeIntervalSince(lastInterstitialAt) >= Self.minInterstitialGap
    }
}

@MainActor
final class AppSessionManager: ObservableObject {
    static let shared = AppSessionManager()

    @Published private(set) var sessionCount: Int
    @Published private(set) var sessionDuration: TimeInterval = 0
    @Published private(set) var onboardingCompleted: Bool
    @Published private(set) var isBannerEligible = false

    private let defaults: UserDefaults
    private let sessionGapThreshold: TimeInterval = 5 * 60
    private var activeStartedAt: Date?
    private var accumulatedActiveDuration: TimeInterval = 0
    private var lastBackgroundDate: Date?
    private var tickerTask: Task<Void, Never>?

    private enum Key {
        static let sessionCount = "session.count"
        static let onboardingCompleted = "onboarding.completed"
        static let lastInterstitialAt = "ads.interstitial.lastShownAt"
        static let lastBackgroundAt = "session.lastBackgroundAt"
    }

    private init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.sessionCount = defaults.integer(forKey: Key.sessionCount)
        self.onboardingCompleted = defaults.bool(forKey: Key.onboardingCompleted)

        if let lastBackground = defaults.object(forKey: Key.lastBackgroundAt) as? Date {
            self.lastBackgroundDate = lastBackground
        }

        refreshDerivedState(now: .now)
    }

    var isReturningUser: Bool {
        sessionCount >= 2
    }

    var lastInterstitialDate: Date? {
        defaults.object(forKey: Key.lastInterstitialAt) as? Date
    }

    var canPresentInterstitial: Bool {
        AdPolicy(onboardingCompleted: onboardingCompleted).allowsInterstitial(
            sessionDuration: sessionDuration,
            isReturningUser: isReturningUser,
            lastInterstitialAt: lastInterstitialDate
        )
    }

    func handleScenePhase(_ phase: ScenePhase) {
        switch phase {
        case .active:
            becomeActive()
        case .inactive, .background:
            resignActive()
        @unknown default:
            break
        }
    }

    func completeOnboarding() {
        guard !onboardingCompleted else { return }
        onboardingCompleted = true
        defaults.set(true, forKey: Key.onboardingCompleted)
        refreshDerivedState(now: .now)
    }

    func noteInterstitialShown(at date: Date = .now) {
        defaults.set(date, forKey: Key.lastInterstitialAt)
        refreshDerivedState(now: date)
    }

    private func becomeActive(now: Date = .now) {
        guard activeStartedAt == nil else {
            refreshDerivedState(now: now)
            return
        }

        let shouldStartNewSession: Bool
        if sessionCount == 0 {
            shouldStartNewSession = true
        } else if let lastBackgroundDate {
            shouldStartNewSession = now.timeIntervalSince(lastBackgroundDate) >= sessionGapThreshold
        } else {
            shouldStartNewSession = false
        }

        if shouldStartNewSession {
            accumulatedActiveDuration = 0
            sessionCount += 1
            defaults.set(sessionCount, forKey: Key.sessionCount)
        }

        activeStartedAt = now
        startTicker()
        refreshDerivedState(now: now)
    }

    private func resignActive(now: Date = .now) {
        guard let activeStartedAt else { return }
        accumulatedActiveDuration += now.timeIntervalSince(activeStartedAt)
        self.activeStartedAt = nil
        lastBackgroundDate = now
        defaults.set(now, forKey: Key.lastBackgroundAt)
        stopTicker()
        refreshDerivedState(now: now)
    }

    private func refreshDerivedState(now: Date) {
        if let activeStartedAt {
            sessionDuration = accumulatedActiveDuration + now.timeIntervalSince(activeStartedAt)
        } else {
            sessionDuration = accumulatedActiveDuration
        }

        let policy = AdPolicy(onboardingCompleted: onboardingCompleted)
        isBannerEligible = policy.allowsBanner(sessionDuration: sessionDuration)
    }

    private func startTicker() {
        guard tickerTask == nil else { return }
        tickerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard let self else { return }
                self.refreshDerivedState(now: .now)
            }
        }
    }

    private func stopTicker() {
        tickerTask?.cancel()
        tickerTask = nil
    }
}
