import Foundation
import SwiftUI

@MainActor
final class AppViewModel: ObservableObject {
    // Services
    let persistence: PersistenceServiceProtocol = PersistenceService()
    let auth: AuthManager = AuthManager()
    
    // App state
    @Published var profile: UserProfile = .default
    @Published var dailyStatus: DailyStatus = .notAttempted
    @Published var currentWord: Word?
    @Published var currentIndex: Int = 0
    @Published var lastAnswerCorrect: Bool = true
    @Published var showLock: Bool = false
    @Published var isDarkModeEnabled: Bool = true
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    init() {
        loadInitialState()
    }
    
    func bootstrap() {
        print("App bootstrapped successfully")
    }
    
    private func loadInitialState() {
        profile = persistence.load(UserProfile.self, key: PersistKeys.userProfile) ?? .default
        isDarkModeEnabled = true
    }
    
    func selectSentence(_ sentence: ExampleSentence) {
        lastAnswerCorrect = sentence.isCorrect
        if sentence.isCorrect {
            profile.score += 10
            persistence.save(profile, key: PersistKeys.userProfile)
        }
    }
    
    func shareCardImage() -> UIImage {
        let card = ShareCardView(
            username: profile.username,
            streak: profile.streakDays,
            score: profile.score
        )
        return Snapshotter.snapshot(view: card)
    }
}
