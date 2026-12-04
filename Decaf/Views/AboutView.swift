import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(TipStore.self) private var store
    @Environment(\.openURL) private var openURL

    @State private var showingTipJar = false

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 0) {
                    header

                    divider

                    rowButton("Support Decaf") { showingTipJar = true }

                    divider

                    rowButton("Privacy Policy") {
                        if let url = URL(string: "https://artdecaf.app/privacy") {
                            openURL(url)
                        }
                    }

                    rowButton("contactdecaf@gmail.com") {
                        if let url = URL(string: "mailto:contactdecaf@gmail.com") {
                            openURL(url)
                        }
                    }

                    divider

                    museumNote

                    divider

                    doneButton
                        .padding(.top, 32)
                        .padding(.bottom, 56)
                }
            }
        }
        .sheet(isPresented: $showingTipJar) {
            TipJarView(
                store: store,
                dismiss: { showingTipJar = false },
                title: "Enjoying Decaf?",
                message: "Tips from people who love the app help us grow the collection, get it in front of more people, and uphold our promise of no ads. We really appreciate any contribution."
            )
        }
    }

    // MARK: - Sections

    private var header: some View {
        VStack(spacing: 8) {
            Text("Decaf")
                .font(.system(.title, design: .serif))
                .foregroundStyle(Theme.ink)

            if !version.isEmpty {
                Text("Version \(version)")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 48)
        .padding(.bottom, 32)
    }

    private var museumNote: some View {
        Text("Artwork sourced from the Metropolitan Museum of Art, Rijksmuseum, Art Institute of Chicago, Cleveland Museum of Art, Belvedere Museum, National Gallery of Art, Smithsonian American Art Museum, Freer Gallery of Art & Sackler Gallery, and Walters Art Museum.")
            .font(.caption)
            .foregroundStyle(Theme.muted)
            .multilineTextAlignment(.center)
            .lineSpacing(4)
            .padding(.horizontal, 32)
            .padding(.vertical, 24)
    }

    private var doneButton: some View {
        Button { dismiss() } label: {
            Text("Done")
                .font(.system(.callout, design: .serif))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 40)
                .padding(.vertical, 13)
                .overlay(Rectangle().stroke(Theme.ink.opacity(0.25), lineWidth: 0.5))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Components

    private var divider: some View {
        Theme.hairline.frame(height: 0.5)
    }

    private func rowButton(_ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(label)
                    .font(.system(.callout, design: .serif))
                    .foregroundStyle(Theme.ink)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .light))
                    .foregroundStyle(Theme.muted)
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 28)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    AboutView()
        .environment(TipStore())
}
