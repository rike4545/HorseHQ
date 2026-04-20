import SwiftUI

enum AffiliateResources {
    static let horseSuppliesURL = URL(string: "https://amzn.to/3ZZW1Im")!
}

struct HorseSuppliesAffiliateRow: View {
    var body: some View {
        Link(destination: AffiliateResources.horseSuppliesURL) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Horse supplies (affiliate)")
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text("Tack, grooming, barn, and training gear picks.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("Opening this supports the app at no added cost to you.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open horse supplies affiliate link")
    }
}
