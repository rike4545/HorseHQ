import Foundation
import GoogleMobileAds
#if canImport(UIKit)
import UIKit
#endif

enum AdMobConfig {
    static let appID = "ca-app-pub-9917450718827221~6111286505"
    static let bannerAdUnitID = "ca-app-pub-9917450718827221/1334328896"
    static let interstitialAdUnitID = ""
    static let testBannerAdUnitID = "ca-app-pub-3940256099942544/2435281174"
    static let testInterstitialAdUnitID = "ca-app-pub-3940256099942544/4411468910"
}

@MainActor
final class AdMobManager: NSObject, FullScreenContentDelegate {
    static let shared = AdMobManager()

    private var started = false
    private var interstitialAd: InterstitialAd?
    private var isLoadingInterstitial = false
    private var isPresentingInterstitial = false

    override init() {}

    /// True when consent allows ads and Remove Ads has not been bought.
    var adsAllowed: Bool {
        AdConsentGate.shared.canRequestAds && !RemoveAdsStore.shared.isAdFree
    }

    /// Call after `AdConsentGate` has run; the gate starts the Mobile Ads SDK.
    func startIfNeeded() {
        guard !started, adsAllowed else { return }
        started = true
        loadInterstitialIfNeeded()
    }

    func bannerUnitID() -> String {
        #if DEBUG
        return AdMobConfig.testBannerAdUnitID
        #else
        return AdMobConfig.bannerAdUnitID
        #endif
    }

    func maybePresentInterstitial() {
        guard adsAllowed else { return }
        guard AppSessionManager.shared.canPresentInterstitial else {
            loadInterstitialIfNeeded()
            return
        }
        guard !isPresentingInterstitial else { return }
        guard let interstitialAd else {
            loadInterstitialIfNeeded()
            return
        }

        let rootViewController = rootViewController()
        do {
            _ = try interstitialAd.canPresent(from: rootViewController)
            isPresentingInterstitial = true
            AppSessionManager.shared.noteInterstitialShown()
            self.interstitialAd = nil
            interstitialAd.present(from: rootViewController)
        } catch {
            self.interstitialAd = nil
            isPresentingInterstitial = false
            loadInterstitialIfNeeded()
        }
    }

    func loadInterstitialIfNeeded() {
        guard started, adsAllowed else { return }
        guard !isLoadingInterstitial else { return }
        guard interstitialAd == nil else { return }
        guard let adUnitID = interstitialUnitID() else { return }

        isLoadingInterstitial = true
        InterstitialAd.load(with: adUnitID, request: Request()) { [weak self] ad, _ in
            guard let manager = self else { return }
            Task { @MainActor in
                manager.isLoadingInterstitial = false
                manager.interstitialAd = ad
                manager.interstitialAd?.fullScreenContentDelegate = manager
            }
        }
    }

    private func interstitialUnitID() -> String? {
        #if DEBUG
        return AdMobConfig.testInterstitialAdUnitID
        #else
        return AdMobConfig.interstitialAdUnitID.isEmpty ? nil : AdMobConfig.interstitialAdUnitID
        #endif
    }

    private func rootViewController() -> UIViewController? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)?
            .rootViewController
    }

    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        isPresentingInterstitial = false
        loadInterstitialIfNeeded()
    }

    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: any Error) {
        isPresentingInterstitial = false
        interstitialAd = nil
        loadInterstitialIfNeeded()
    }
}
