import SwiftUI

struct ShareCardDetailView: View {
    let card: ShareCard
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var app: AppViewModel
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()
                
                // Preview of the share card
                shareCardPreview
                
                Spacer()
                
                // Share button
                Button {
                    shareCard()
                } label: {
                    Label("Share on Social Media", systemImage: "square.and.arrow.up")
                        .font(.headline.weight(.bold))
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color.blue))
                        .foregroundColor(.white)
                }
                
                Text("Share your progress and inspire others to learn!")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Share Progress")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .tint(.white)
    }
    
    private var shareCardPreview: some View {
        VStack(spacing: 16) {
            Text(card.title)
                .font(.title.weight(.black))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            Text(card.mainValue)
                .font(.system(size: 48, weight: .black, design: .rounded))
                .foregroundColor(cardColor)
            
            if let secondary = card.secondaryValue {
                Text(secondary)
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.8))
            }
            
            Text(card.subtitle)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            HStack {
                Text("@\(card.username)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                
                Text("•")
                    .foregroundColor(.secondary)
                
                Text("WordPulse")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.blue)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(LinearGradient(
                    colors: [Color.black, cardColor.opacity(0.2)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(cardColor.opacity(0.3), lineWidth: 1)
        )
    }
    
    private var cardColor: Color {
        switch card.type {
        case .streak: return .orange
        case .score: return .yellow
        case .rank: return .blue
        case .weekly: return .green
        }
    }
    
    private func shareCard() {
        let image = app.generateShareImage(for: card)
        let text = generateShareText()
        
        let sheet = UIActivityViewControllerRepresentable(
            activityItems: [text, image]
        )
        sheet.present()
        dismiss()
    }
    
    private func generateShareText() -> String {
        switch card.type {
        case .streak:
            return "🔥 I'm on a \(app.profile.streakDays)-day streak learning vocabulary with WordPulse! Can you beat it? #WordPulse #VocabularyLearning #DailyHabits"
        case .score:
            return "⭐ Just hit \(app.profile.score) points on WordPulse! Building my vocabulary one word at a time 📚 #WordPulse #VocabularyMaster #Learning"
        case .rank:
            return "🏆 Climbed to rank #47 on the WordPulse leaderboard! Who wants to challenge me? #WordPulse #Leaderboard #VocabularyChallenge"
        case .weekly:
            return "📊 Another productive week with WordPulse! Consistency is key to vocabulary growth 💪 #WordPulse #WeeklyGoals #VocabularyLearning"
        }
    }
}

#Preview {
    ShareCardDetailView(card: ShareCard(
        type: .streak,
        title: "🔥 STREAK POWER!",
        subtitle: "I'm on fire with WordPulse!",
        mainValue: "47 days",
        secondaryValue: "1,284 points",
        username: "vocab_master"
    ))
    .environmentObject(AppViewModel())
}
