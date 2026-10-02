import Foundation

enum TipTrigger {

    // MARK: - Keys

    private enum Keys {
        static let paintingsViewed   = "tip.paintingsViewed"
        static let paintingsSaved    = "tip.paintingsSaved"
        static let hasTier1Shown     = "tip.hasTier1Shown"
        static let hasTier2Shown     = "tip.hasTier2Shown"
        static let lastTipPromptDate = "tip.lastTipPromptDate"
    }

    // MARK: - Counters

    static func incrementPaintingsViewed() {
        let n = UserDefaults.standard.integer(forKey: Keys.paintingsViewed)
        UserDefaults.standard.set(n + 1, forKey: Keys.paintingsViewed)
    }

    static func incrementPaintingsSaved() {
        let n = UserDefaults.standard.integer(forKey: Keys.paintingsSaved)
        UserDefaults.standard.set(n + 1, forKey: Keys.paintingsSaved)
    }

    // MARK: - Checks

    static func checkTier1() -> Bool {
        let viewed = UserDefaults.standard.integer(forKey: Keys.paintingsViewed)
        let shown  = UserDefaults.standard.bool(forKey: Keys.hasTier1Shown)
        return viewed >= 50 && !shown && !isOnCooldown
    }

    static func checkTier2() -> Bool {
        let saved = UserDefaults.standard.integer(forKey: Keys.paintingsSaved)
        let shown = UserDefaults.standard.bool(forKey: Keys.hasTier2Shown)
        return saved >= 25 && !shown && !isOnCooldown
    }

    // MARK: - Mark shown

    static func markTier1Shown() {
        UserDefaults.standard.set(true, forKey: Keys.hasTier1Shown)
        UserDefaults.standard.set(Date.now, forKey: Keys.lastTipPromptDate)
    }

    static func markTier2Shown() {
        UserDefaults.standard.set(true, forKey: Keys.hasTier2Shown)
        UserDefaults.standard.set(Date.now, forKey: Keys.lastTipPromptDate)
    }

    // MARK: - Cooldown

    private static var isOnCooldown: Bool {
        guard let last = UserDefaults.standard.object(forKey: Keys.lastTipPromptDate) as? Date else {
            return false
        }
        return Date.now.timeIntervalSince(last) < 30 * 24 * 60 * 60
    }
}
