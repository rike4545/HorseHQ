import SwiftUI
import GoogleMobileAds
#if canImport(UIKit)
import UIKit
#endif

struct AdBannerView: View {
    @Environment(\.magicTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let adSize = AdSizeBanner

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

            AdBannerRepresentable(adSize: adSize)
                .frame(width: adSize.size.width, height: adSize.size.height)
                .frame(maxWidth: .infinity)
                .frame(height: adSize.size.height)
                .clipped()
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
        uiView.adSize = adSize
        uiView.rootViewController = rootViewController()
    }

    private func rootViewController() -> UIViewController? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)?
            .rootViewController
    }
}
