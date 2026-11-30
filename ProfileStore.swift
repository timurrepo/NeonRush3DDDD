import Foundation

/// Lightweight local-only profile and progression storage.
final class ProfileStore {
    private let defaults = UserDefaults.standard
    private let nameKey = "neonrush.profile.name"
    private let bestKey = "neonrush.progress.best"
    private let totalRunsKey = "neonrush.progress.runs"
    private let totalScoreKey = "neonrush.progress.totalScore"

    var playerName: String {
        get { return defaults.string(forKey: nameKey) ?? "Pilot" }
        set { defaults.set(newValue, forKey: nameKey) }
    }

    var bestScore: Int { return defaults.integer(forKey: bestKey) }
    var totalRuns: Int { return defaults.integer(forKey: totalRunsKey) }
    var totalScore: Int { return defaults.integer(forKey: totalScoreKey) }

    func record(score: Int) {
        defaults.set(totalRuns + 1, forKey: totalRunsKey)
        defaults.set(totalScore + score, forKey: totalScoreKey)
        if score > bestScore {
            defaults.set(score, forKey: bestKey)
        }
    }

    var pilotLevel: Int {
        return max(1, Int(sqrt(Double(max(totalScore, 0)) / 250.0)) + 1)
    }
}
