import SwiftUI

struct EmptyStateView: View {
    let title: String
    let subtitle: String
    let sfSymbol: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: sfSymbol)
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text(title)
                .font(.title2)
                .fontWeight(.medium)
            Text(subtitle)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
