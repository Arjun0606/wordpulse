import Foundation

struct UserProfile: Codable, Equatable {
    var username: String
    var score: Int
    var streakDays: Int
    var longestStreak: Int
    var totalChallengesCompleted: Int
    var totalChallengesAttempted: Int
    var daysPlayed: Int
    var proActive: Bool
    var autoDownloadAIPacks: Bool
    var joinedDate: Date
    var lastActiveDate: Date
    
    static let `default` = UserProfile(
        username: "player\(Int.random(in: 1000...9999))",
        score: 0,
        streakDays: 0,
        longestStreak: 0,
        totalChallengesCompleted: 0,
        totalChallengesAttempted: 0,
        daysPlayed: 0,
        proActive: false,
        autoDownloadAIPacks: true,
        joinedDate: Date(),
        lastActiveDate: Date()
    )
    
    var accuracy: Double {
        guard totalChallengesAttempted > 0 else { return 0.0 }
        return Double(totalChallengesCompleted) / Double(totalChallengesAttempted) * 100
    }
}

struct LeaderboardEntry: Identifiable, Codable, Equatable {
    let id: UUID
    var username: String
    var score: Int
    var streak: Int
    var rank: Int
    var isCurrentUser: Bool

    init(id: UUID = UUID(), username: String, score: Int, streak: Int, rank: Int, isCurrentUser: Bool = false) {
        self.id = id
        self.username = username
        self.score = score
        self.streak = streak
        self.rank = rank
        self.isCurrentUser = isCurrentUser
    }
}

enum LeaderboardPeriod: String, CaseIterable {
    case thisWeek = "This Week"
    case thisMonth = "This Month" 
    case allTime = "All Time"
    
    var sortKey: String {
        switch self {
        case .thisWeek: return "weeklyScore"
        case .thisMonth: return "monthlyScore"
        case .allTime: return "score"
        }
    }
}

struct ShareCard: Identifiable {
    let id = UUID()
    let type: ShareType
    let title: String
    let subtitle: String
    let mainValue: String
    let secondaryValue: String?
    let username: String
    
    enum ShareType {
        case streak
        case score
        case rank
        case weekly
    }
}
