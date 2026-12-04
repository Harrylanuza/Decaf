import StoreKit
import Observation

@Observable
@MainActor
final class TipStore {

    static let productIDs: [String] = [
        "com.harrylanuza.app.tip.small",
        "com.harrylanuza.app.tip.medium",
        "com.harrylanuza.app.tip.large"
    ]

    private(set) var products: [Product] = []
    private(set) var isPurchasing = false
    private(set) var purchaseError: String?
    private(set) var lastPurchasedProductID: String?

    init() {
        Task {
            await listenForTransactions()
        }
    }

    func loadProducts() async {
        do {
            let fetched = try await Product.products(for: Self.productIDs)
            products = fetched.sorted { $0.price < $1.price }
        } catch {
            purchaseError = "Couldn't load tip options. Please try again."
        }
    }

    func purchase(_ product: Product) async {
        isPurchasing = true
        purchaseError = nil
        defer { isPurchasing = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                lastPurchasedProductID = transaction.productID
                await transaction.finish()
            case .userCancelled:
                break
            case .pending:
                purchaseError = "Your purchase is pending approval."
            @unknown default:
                break
            }
        } catch StoreKitError.userCancelled {
            // Defensive — userCancelled normally surfaces via the result enum, not as a throw
        } catch Product.PurchaseError.purchaseNotAllowed {
            purchaseError = "Purchases aren't allowed on this device."
        } catch let error as StoreKitError {
            if case .networkError = error {
                purchaseError = "No internet connection. Please try again."
            } else {
                purchaseError = "Something went wrong. Please try again."
            }
        } catch {
            purchaseError = "Something went wrong. Please try again."
        }
    }

    /// Forgets the last successful purchase so a tip from an earlier sheet
    /// can't be mistaken for one made in the sheet that's opening now.
    func clearLastPurchase() {
        lastPurchasedProductID = nil
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.verificationFailed
        case .verified(let value):
            return value
        }
    }

    private func listenForTransactions() async {
        for await result in Transaction.updates {
            do {
                let transaction = try checkVerified(result)
                lastPurchasedProductID = transaction.productID
                await transaction.finish()
            } catch {
                // Verification failed — transaction intentionally not finished
            }
        }
    }
}

private enum StoreError: Error {
    case verificationFailed
}
