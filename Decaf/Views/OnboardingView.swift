import SwiftUI

struct OnboardingView: View {
    let onComplete: () -> Void

    @State private var page = 0

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    slide(
                        title: "A quiet place to look at paintings.",
                        body: "Over 23,000 public domain works from the world's greatest museums — yours to explore, free from noise."
                    )
                    .tag(0)

                    slide(
                        title: "Swipe to explore.",
                        body: "Scroll through paintings at your own pace. It's a giant shuffle of art. No algorithms to show you exactly what you want to see, and no ads ever."
                    )
                    .tag(1)

                    slide(
                        title: "Save your favorites.",
                        body: "Double tap a painting or tap the cup icon to save it to your collection. Revisit everything you've saved in Your Cup anytime."
                    )
                    .tag(2)

                    slide(
                        title: "Share and explore.",
                        body: "Tap the paper plane to share a painting with someone you care about.",
                        secondBody: "Tap the museum credit at the bottom of any painting to learn more about the work and the artist."
                    )
                    .tag(3)

                    finalSlide
                        .tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Page indicator and Begin button sit below the slides.
                VStack(spacing: 36) {
                    pageIndicator

                    beginButton
                        .opacity(page == 4 ? 1 : 0)
                        .allowsHitTesting(page == 4)
                        .animation(.easeInOut(duration: 0.4), value: page)
                }
                .padding(.bottom, 56)
            }
        }
    }

    // MARK: - Slides

    private func slide(title: String, body: String, secondBody: String? = nil) -> some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 20) {
                Text(title)
                    .font(.system(.title3, design: .serif))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)

                Text(body)
                    .font(.system(.callout))
                    .foregroundStyle(Theme.body)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)

                if let secondBody {
                    Text(secondBody)
                        .font(.system(.callout))
                        .foregroundStyle(Theme.body)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                }
            }
            .padding(.horizontal, 48)
            .frame(maxWidth: 560)

            Spacer()
            Spacer()
        }
    }

    // The last slide is deliberately sparse — the simplicity is the message.
    private var finalSlide: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("Take your time.")
                .font(.system(.title3, design: .serif))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 48)
                .frame(maxWidth: 560)

            Spacer()
            Spacer()
        }
    }

    // MARK: - Controls

    // Three thin rules — typographic rather than dot-based.
    private var pageIndicator: some View {
        HStack(spacing: 10) {
            ForEach(0..<5, id: \.self) { i in
                Rectangle()
                    .fill(page == i ? Theme.body : Theme.body.opacity(0.22))
                    .frame(width: 20, height: 1)
                    .animation(.easeInOut(duration: 0.2), value: page)
            }
        }
    }

    private var beginButton: some View {
        Button {
            onComplete()
        } label: {
            Text("Begin")
                .font(.system(.callout, design: .serif))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 40)
                .padding(.vertical, 13)
                .overlay(Rectangle().stroke(Theme.ink.opacity(0.25), lineWidth: 0.5))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    OnboardingView { }
}
