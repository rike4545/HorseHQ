import SwiftUI
import GoogleMobileAds
#if canImport(UIKit)
import UIKit
#endif

struct AdBannerView: View {
    @Environment(\.magicTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    @State private var bannerWidth: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "megaphone.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(theme.accent)
                Text("Ad Sponsor:")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
            }

            // Large adaptive banner: Google picks the height for this width,
            // and the slot is exactly that tall so the ad is never cut off.
            Color.clear
                .frame(height: bannerWidth > 0 ? largeAnchoredAdaptiveBanner(width: bannerWidth).size.height : 0)
                .frame(maxWidth: .infinity)
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { bannerWidth = $0 }
                .overlay {
                    if bannerWidth > 0 {
                        let adSize = largeAnchoredAdaptiveBanner(width: bannerWidth)
                        AdBannerRepresentable(adSize: adSize)
                            .frame(width: adSize.size.width, height: adSize.size.height)
                    }
                }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(cardFill, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            theme.accent.opacity(0.38),
                            Color.white.opacity(0.26)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Ad Sponsor")
    }

    private var cardFill: AnyShapeStyle {
        if colorScheme == .light {
            return AnyShapeStyle(Color.white.opacity(0.92))
        }
        return AnyShapeStyle(Color.black.opacity(0.30))
    }
}

private struct AdBannerRepresentable: UIViewRepresentable {
    let adSize: AdSize

    func makeUIView(context: Context) -> BannerView {
        let banner = BannerView(adSize: adSize)
        banner.adUnitID = AdMobManager.shared.bannerUnitID()
        banner.rootViewController = rootViewController()
        banner.clipsToBounds = true
        banner.load(Request())
        return banner
    }

    func updateUIView(_ uiView: BannerView, context: Context) {
        uiView.rootViewController = rootViewController()
        // Only when the width really changes (rotation); setting the same size
        // again would request a new ad on every SwiftUI update.
        if !isAdSizeEqualToSize(size1: uiView.adSize, size2: adSize) {
            uiView.adSize = adSize
        }
    }

    private func rootViewController() -> UIViewController? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)?
            .rootViewController
    }
}
