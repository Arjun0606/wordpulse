import Foundation

enum DailyStatus: String, Codable {
    case notAttempted = "NotAttempted"
    case inProgress = "InProgress"
    case locked = "Locked"
    case completed = "Completed"
}

struct DailyConfig: Codable, Equatable {
    var challengeTimes: [DateComponents] // exactly 3
    static let `default` = DailyConfig(challengeTimes: [
        DateComponents(hour: 9, minute: 0),
        DateComponents(hour: 15, minute: 0),
        DateComponents(hour: 21, minute: 0)
    ])
}
