import Foundation

protocol PersistenceServiceProtocol {
    func save<T: Codable>(_ value: T, key: String)
    func load<T: Codable>(_ type: T.Type, key: String) -> T?
    func remove(key: String)
}

final class PersistenceService: PersistenceServiceProtocol {
    private let defaults = UserDefaults.standard

    func save<T: Codable>(_ value: T, key: String) {
        do {
            let data = try JSONEncoder().encode(value)
            defaults.set(data, forKey: key)
        } catch {
            print("[Persistence] save error for key=\(key): \(error)")
        }
    }

    func load<T: Codable>(_ type: T.Type, key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            print("[Persistence] load error for key=\(key): \(error)")
            return nil
        }
    }

    func remove(key: String) {
        defaults.removeObject(forKey: key)
    }
}

enum PersistKeys {
    static let userProfile = "wp.user.profile"
    static let dailyState = "wp.daily.state"
    static let dailyDate = "wp.daily.date"
    static let currentIndex = "wp.daily.currentIndex"
    static let adUnlockedDate = "wp.ads.unlocked.date"
    static let config = "wp.daily.config"
    static let wordProgress = "wp.word.progress"
    static let extraLives = "wp.iap.extraLives"
    static let proActive = "wp.iap.proActive"
}
