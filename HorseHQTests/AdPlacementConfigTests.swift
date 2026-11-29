import Foundation
import Testing
@testable import HorseHQ

/// Guards the ad setup: debug and test builds must only ever request Google's
/// sample units (live impressions from development break AdMob policy), live
/// units must belong to this publisher account, and the app ID in Info.plist
/// must match the one the code starts the SDK with.
@MainActor
struct AdPlacementConfigTests {
    private let googleTestUnit = "ca-app-pub-3940256099942544/"
    private let publisherUnit = "ca-app-pub-9917450718827221/"
    private let publisherApp = "ca-app-pub-9917450718827221~"

    private func infoPlistAppID() -> String? {
        Bundle.main.object(forInfoDictionaryKey: "GADApplicationIdentifier") as? String
    }

    @Test func debugBuildsUseGoogleTestBanner() {
        #expect(AdMobManager.shared.bannerUnitID() == AdMobConfig.testBannerAdUnitID)
        #expect(AdMobConfig.testBannerAdUnitID.hasPrefix(googleTestUnit))
        #expect(AdMobConfig.testInterstitialAdUnitID.hasPrefix(googleTestUnit))
    }

    @Test func liveBannerBelongsToPublisher() {
        #expect(AdMobConfig.bannerAdUnitID.hasPrefix(publisherUnit))
        // No live interstitial unit yet: release builds skip interstitials until one is set.
        #expect(AdMobConfig.interstitialAdUnitID.isEmpty || AdMobConfig.interstitialAdUnitID.hasPrefix(publisherUnit))
    }

    @Test func infoPlistAppIDMatchesCode() {
        #expect(AdMobConfig.appID.hasPrefix(publisherApp))
        #expect(infoPlistAppID() == AdMobConfig.appID)
    }
}
