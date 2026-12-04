import Foundation
import GoogleMobileAds

enum AdMobConfig {
    static let appID = "ca-app-pub-9917450718827221~6111286505"
    static let bannerAdUnitID = "ca-app-pub-9917450718827221/1334328896"
    static let testBannerAdUnitID = "ca-app-pub-3940256099942544/2435281174"
}

/// HorseHQ shows one kind of ad: the banner.
@MainActor
final class AdMobManager {
    static let shared = AdMobManager()

    private var started = false

    private init() {}

    /// True when consent allows ads and Remove Ads has not been bought.
    var adsAllowed: Bool {
        AdConsentGate.shared.canRequestAds && !RemoveAdsStore.shared.isAdFree
    }

    /// Call after `AdConsentGate` has run; the gate starts the Mobile Ads SDK.
    func startIfNeeded() {
        guard !started, adsAllowed else { return }
        started = true
    }

    func bannerUnitID() -> String {
        #if DEBUG
        return AdMobConfig.testBannerAdUnitID
        #else
        return AdMobConfig.bannerAdUnitID
        #endif
    }
}
