import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var app: AppViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showEditProfile = false
    @State private var selectedShareCard: ShareCard?
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    profileHeader
                    streakAndScore
                    statisticsSection
                    sharingSection
                    accountSection
                }
                .padding()
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit") { showEditProfile = true }
                }
            }
            .sheet(isPresented: $showEditProfile) {
                EditProfileView()
                    .environmentObject(app)
            }
            .sheet(item: $selectedShareCard) { card in
                ShareCardDetailView(card: card)
                    .environmentObject(app)
            }
        }
        .tint(.white)
    }
    
    private var profileHeader: some View {
        VStack(spacing: 16) {
            VStack(spacing: 8) {
                Text("@\(app.profile.username)")
                    .font(.title.weight(.bold))
                    .foregroundColor(.white)
                
                Text("Joined \(formattedJoinDate)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.05)))
    }
    
    private var streakAndScore: some View {
        HStack(spacing: 16) {
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                    Text("CURRENT STREAK")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)
                }
                
                Text("\(app.profile.streakDays)")
                    .font(.system(size: 48, weight: .black, design: .rounded))
                    .foregroundColor(.orange)
                
                Text("days")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.05)))
            
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                    Text("TOTAL SCORE")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)
                }
                
                Text("\(app.profile.score)")
                    .font(.system(size: 48, weight: .black, design: .rounded))
                    .foregroundColor(.yellow)
                
                Text("points")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.05)))
        }
    }
    
    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Statistics")
                .font(.headline.weight(.bold))
                .foregroundColor(.white)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                statCard("Days Played", value: "\(app.profile.daysPlayed)", icon: "calendar")
                statCard("Challenges", value: "\(app.profile.totalChallengesCompleted)", icon: "checkmark.circle")
                statCard("Accuracy", value: String(format: "%.1f%%", app.profile.accuracy), icon: "target")
                statCard("Best Streak", value: "\(app.profile.longestStreak) days", icon: "flame")
            }
        }
    }
    
    private var sharingSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Share Your Progress")
                .font(.headline.weight(.bold))
                .foregroundColor(.white)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                shareButton("Share Streak", icon: "flame.fill", color: .orange) {
                    selectedShareCard = createShareCard(.streak)
                }
                
                shareButton("Share Score", icon: "star.fill", color: .yellow) {
                    selectedShareCard = createShareCard(.score)
                }
                
                shareButton("Share Rank", icon: "trophy.fill", color: .blue) {
                    selectedShareCard = createShareCard(.rank)
                }
                
                shareButton("Weekly Summary", icon: "chart.line.uptrend.xyaxis", color: .green) {
                    selectedShareCard = createShareCard(.weekly)
                }
            }
        }
    }
    
    private var accountSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Account")
                .font(.headline.weight(.bold))
                .foregroundColor(.white)
            
            VStack(spacing: 0) {
                accountRow("Sign Out", icon: "arrow.right.square", isDestructive: true) {
                    app.auth.signOut()
                }
            }
            .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.05)))
        }
    }
    
    // MARK: - Helper Views
    
    private func statCard(_ title: String, value: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
            
            Text(value)
                .font(.title2.weight(.bold))
                .foregroundColor(.white)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.05)))
    }
    
    private func shareButton(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.05)))
        }
    }
    
    private func accountRow(_ title: String, icon: String, isDestructive: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .frame(width: 24)
                    .foregroundColor(isDestructive ? .red : .blue)
                
                Text(title)
                    .foregroundColor(isDestructive ? .red : .white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
    }
    
    // MARK: - Helpers
    
    private var formattedJoinDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: app.profile.joinedDate)
    }
    
    private func createShareCard(_ type: ShareCard.ShareType) -> ShareCard {
        switch type {
        case .streak:
            return ShareCard(
                type: .streak,
                title: "🔥 STREAK POWER!",
                subtitle: "I'm on fire with WordPulse!",
                mainValue: "\(app.profile.streakDays) days",
                secondaryValue: "\(app.profile.score) points",
                username: app.profile.username
            )
        case .score:
            return ShareCard(
                type: .score,
                title: "⭐ VOCAB MASTER!",
                subtitle: "Building my vocabulary daily!",
                mainValue: "\(app.profile.score) points",
                secondaryValue: "\(app.profile.streakDays) day streak",
                username: app.profile.username
            )
        case .rank:
            return ShareCard(
                type: .rank,
                title: "🏆 LEADERBOARD CLIMB!",
                subtitle: "Check out my WordPulse ranking!",
                mainValue: "#47", // TODO: Get actual rank from leaderboard
                secondaryValue: "\(app.profile.score) points",
                username: app.profile.username
            )
        case .weekly:
            return ShareCard(
                type: .weekly,
                title: "📊 WEEKLY PROGRESS!",
                subtitle: "Another productive week!",
                mainValue: "\(app.profile.totalChallengesCompleted) challenges",
                secondaryValue: String(format: "%.1f%% accuracy", app.profile.accuracy),
                username: app.profile.username
            )
        }
    }
}

#Preview {
    NavigationStack {
        ProfileView()
            .environmentObject(AppViewModel())
    }
}
