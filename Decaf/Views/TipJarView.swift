import StoreKit
import SwiftUI

struct TipJarView: View {
    let store: TipStore
    let dismiss: () -> Void
    let title: String
    let message: String
    var dismissLabel: String = "Maybe later"

    @State private var purchasingID: String?
    @State private var showingThanks = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                Group {
                    if showingThanks {
                        thanksContent
                            .transition(.opacity)
                    } else {
                        tipContent
                            .transition(.opacity)
                    }
                }
                .padding(.top, 48)
                .padding(.bottom, 56)
                .frame(maxWidth: .infinity)
            }
        }
        .task {
            // Clear any purchase from an earlier sheet so it can't trigger
            // the thank-you here.
            store.clearLastPurchase()
            await store.loadProducts()
        }
        .onChange(of: store.isPurchasing) { _, purchasing in
            if !purchasing { purchasingID = nil }
        }
    }

    // MARK: - Content

    private var tipContent: some View {
        VStack(spacing: 28) {
            VStack(spacing: 20) {
                Text(title)
                    .font(.system(.title3, design: .serif))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)

                Text(message)
                    .font(.system(.callout))
                    .foregroundStyle(Theme.body)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
            }
            .padding(.horizontal, 48)

            Theme.hairline
                .frame(height: 0.5)
                .padding(.horizontal, 32)

            tipButtonStack
                .padding(.horizontal, 32)

            if let error = store.purchaseError {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 48)
            }

            dismissButton
        }
    }

    private var thanksContent: some View {
        VStack(spacing: 28) {
            Text("Thank you for supporting Decaf.")
                .font(.system(.title3, design: .serif))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 48)

            doneButton
        }
    }

    private static let roundLabels: [String: String] = [
        "com.harrylanuza.app.tip.small":  "$2",
        "com.harrylanuza.app.tip.medium": "$5",
        "com.harrylanuza.app.tip.large":  "$10"
    ]

    // MARK: - Tip buttons

    @ViewBuilder
    private var tipButtonStack: some View {
        VStack(spacing: 12) {
            if store.products.isEmpty {
                ForEach(0..<3, id: \.self) { _ in
                    Theme.muted.opacity(0.12)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                }
            } else {
                ForEach(store.products) { product in
                    tipButton(for: product)
                }
            }
        }
    }

    private func tipButton(for product: Product) -> some View {
        let isThisOne = purchasingID == product.id

        return Button {
            purchasingID = product.id
            Task {
                await store.purchase(product)
                // Only this sheet's own successful purchase sets the ID to
                // this product; cancelled, pending and failed ones never do.
                if store.lastPurchasedProductID == product.id {
                    withAnimation(.easeInOut(duration: 0.3)) { showingThanks = true }
                }
            }
        } label: {
            ZStack {
                if isThisOne && store.isPurchasing {
                    ProgressView()
                        .tint(Theme.body)
                } else {
                    Text(Self.roundLabels[product.id] ?? product.displayPrice)
                        .font(.system(.callout, design: .serif))
                        .foregroundStyle(Theme.ink)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .overlay(
                Rectangle().stroke(
                    Theme.ink.opacity(isThisOne && store.isPurchasing ? 0.12 : 0.25),
                    lineWidth: 0.5
                )
            )
        }
        .buttonStyle(.plain)
        .disabled(store.isPurchasing)
    }

    // MARK: - Dismiss

    private var dismissButton: some View {
        Button {
            dismiss()
        } label: {
            Text(dismissLabel)
                .font(.system(.callout, design: .serif))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 40)
                .padding(.vertical, 13)
                .overlay(Rectangle().stroke(Theme.ink.opacity(0.25), lineWidth: 0.5))
        }
        .buttonStyle(.plain)
        .disabled(store.isPurchasing)
    }

    private var doneButton: some View {
        Button {
            dismiss()
        } label: {
            Text("Done")
                .font(.system(.callout, design: .serif))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 40)
                .padding(.vertical, 13)
                .overlay(Rectangle().stroke(Theme.ink.opacity(0.25), lineWidth: 0.5))
        }
        .buttonStyle(.plain)
    }
}
