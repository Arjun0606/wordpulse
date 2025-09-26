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

    // MARK: - Share Card Generation
    
    func generateShareImage(for card: ShareCard) -> UIImage {
        let shareView = ShareCardImageView(card: card)
        return Snapshotter.snapshot(view: shareView)
    }
}

struct ShareCardImageView: View {
    let card: ShareCard
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.black, cardColor.opacity(0.3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            VStack(spacing: 20) {
                // WordPulse logo
                Text("WordPulse")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                
                // Main content
                VStack(spacing: 12) {
                    Text(card.title)
                        .font(.system(size: 28, weight: .heavy))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    Text(card.mainValue)
                        .font(.system(size: 56, weight: .black, design: .rounded))
                        .foregroundColor(cardColor)
                    
                    if let secondary = card.secondaryValue {
                        Text(secondary)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    
                    Text(card.subtitle)
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                
                // Footer
                HStack {
                    Text("@\(card.username)")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("•")
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text("Download WordPulse")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(cardColor)
                }
            }
        }
        .frame(width: 600, height: 600)
    }
    
    private var cardColor: Color {
        switch card.type {
        case .streak: return .orange
        case .score: return .yellow
        case .rank: return .blue
        case .weekly: return .green
        }
    }
