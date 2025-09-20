import Foundation

struct UserProfile: Codable, Equatable {
    var username: String
    var score: Int
    var streakDays: Int
    var proActive: Bool
    var autoDownloadAIPacks: Bool

    static let `default` = UserProfile(
        username: "Player",
        score: 0,
        streakDays: 0,
        proActive: false,
        autoDownloadAIPacks: true
    )
}

struct LeaderboardEntry: Identifiable, Codable, Equatable {
    let id: UUID
    var username: String
    var score: Int
    var streak: Int
    var rank: Int

    init(id: UUID = UUID(), username: String, score: Int, streak: Int, rank: Int) {
        self.id = id
        self.username = username
        self.score = score
        self.streak = streak
        self.rank = rank
    }
}
