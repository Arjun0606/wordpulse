import SwiftUI

struct HomeView: View {
    @EnvironmentObject var app: AppViewModel
    @State private var showChallenge = false
    @State private var showStore = false
    @State private var showSettings = false
    @State private var showLeaderboard = false
    @State private var showProfile = false
    @State private var showSignIn = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    header
                    authenticationCard
                    stats
                    dailyStatusCard
                    startButton
                    
                    if !app.auth.isAnonymous {
                        leaderboardPreview
                    }
                    
                    shareButton
                }
                .padding()
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { 
                        if app.auth.isAnonymous {
                            showSignIn = true
                        } else {
                            showProfile = true
                        }
                    } label: {
                        Image(systemName: app.auth.isAnonymous ? "person.circle" : "person.crop.circle.fill")
                    }
                    .accessibilityLabel(app.auth.isAnonymous ? "Sign in" : "View profile")
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack {
                        if !app.auth.isAnonymous {
                            Button { showLeaderboard = true } label: {
                                Image(systemName: "trophy.fill")
                            }
                            .accessibilityLabel("Open leaderboard")
                        }
                        
                        Button { showStore = true } label: {
                            Image(systemName: "cart.fill")
                        }
                        .accessibilityLabel("Open store")
                    }
                }
            }
            .sheet(isPresented: $showChallenge) {
                ChallengeView()
                    .environmentObject(app)
            }
            .sheet(isPresented: $showStore) {
                StoreView()
                    .environmentObject(app)
            }
            .sheet(isPresented: $showProfile) {
                ProfileView()
                    .environmentObject(app)
            }
            .sheet(isPresented: $showLeaderboard) {
                LeaderboardView()
                    .environmentObject(app)
            }
            .sheet(isPresented: $showSignIn) {
                SignInView()
                    .environmentObject(app)
            }
        }
        .tint(.white)
    }
    
    private var header: some View {
        HStack(spacing: 10) {
            Text("WordPulse")
                .font(.system(size: 28, weight: .heavy, design: .rounded))
            Spacer()
        }
        .foregroundColor(.white)
    }
    
    private var authenticationCard: some View {
        Group {
            if app.auth.isAnonymous {
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Playing as Guest")
                                .font(.headline.weight(.semibold))
                            Text("Sign in to save progress and compete")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Button("Sign In") { showSignIn = true }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                    }
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 16).fill(Color.blue.opacity(0.1)))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                )
                .foregroundColor(.white)
            }
        }
    }
    
    private var stats: some View {
        HStack {
            statCard(title: "Score", value: "\(app.profile.score)", icon: "star.fill", color: .yellow)
            statCard(title: "Streak", value: "\(app.profile.streakDays)", icon: "flame.fill", color: .orange)
        }
    }
    
    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.secondary)
            }
            
            Text(value)
                .font(.title.weight(.bold))
                .foregroundColor(.white)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.06)))
    }
    
    private var dailyStatusCard: some View {
        let statusText: String = {
            switch app.dailyStatus {
            case .notAttempted: return "Ready to start"
            case .inProgress: return "In Progress"
            case .locked: return "Locked"
            case .completed: return "Completed"
            }
        }()
        
        let statusColor: Color = {
            switch app.dailyStatus {
            case .notAttempted: return .blue
            case .inProgress: return .orange
            case .locked: return .red
            case .completed: return .green
            }
        }()
        
        return HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Today's Progress")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.secondary)
                
                Text(statusText)
                    .font(.headline.weight(.semibold))
                    .foregroundColor(statusColor)
            }
            
            Spacer()
            
            VStack {
                Text("\(min(app.currentIndex, 3))/3")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.white)
                Text("challenges")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.06)))
    }
    
    private var startButton: some View {
        Button {
            app.startChallenges()
            showChallenge = true
        } label: {
            Text(buttonText)
                .font(.headline.weight(.bold))
                .padding()
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 14).fill(buttonBackground))
                .foregroundColor(buttonForeground)
        }
        .disabled(app.dailyStatus == .completed)
        .accessibilityLabel("Start the daily challenge")
    }
    
    private var buttonText: String {
        switch app.dailyStatus {
        case .notAttempted: return "Start Today's Challenges"
        case .inProgress: return "Continue Challenge"
        case .locked: return "Unlock to Continue"
        case .completed: return "Come Back Tomorrow"
        }
    }
    
    private var buttonBackground: Color {
        switch app.dailyStatus {
        case .completed: return Color.gray.opacity(0.4)
        case .locked: return Color.red.opacity(0.8)
        default: return Color.white
        }
    }
    
    private var buttonForeground: Color {
        switch app.dailyStatus {
        case .completed: return .white.opacity(0.6)
        case .locked: return .white
        default: return .black
        }
    }
    
    private var leaderboardPreview: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Leaderboard")
                    .font(.headline.weight(.semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button("View All") { 
                    showLeaderboard = true 
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.blue)
            }
            
            VStack(spacing: 8) {
                leaderboardRow(rank: 1, username: "vocab_master", score: 2847, isTop: true)
                leaderboardRow(rank: 2, username: "word_wizard", score: 2654, isTop: true)
                leaderboardRow(rank: 3, username: "daily_learner", score: 2398, isTop: true)
                
                if !app.profile.username.isEmpty {
                    Divider()
                        .background(Color.white.opacity(0.2))
                    
                    leaderboardRow(rank: 47, username: app.profile.username, score: app.profile.score, isCurrentUser: true)
                }
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.06)))
    }
    
    private func leaderboardRow(rank: Int, username: String, score: Int, isTop: Bool = false, isCurrentUser: Bool = false) -> some View {
        HStack {
            if isTop {
                Text(rank == 1 ? "🥇" : rank == 2 ? "🥈" : "🥉")
                    .font(.headline)
            } else {
                Text("#\(rank)")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(isCurrentUser ? .blue : .white)
                    .frame(width: 30, alignment: .leading)
            }
            
            Text("@\(username)")
                .font(.subheadline.weight(isCurrentUser ? .bold : .medium))
                .foregroundColor(isCurrentUser ? .blue : .white)
            
            if isCurrentUser {
                Text("(You)")
                    .font(.caption)
                    .foregroundColor(.blue)
            }
            
            Spacer()
            
            Text("\(score)")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(isCurrentUser ? .blue : .secondary)
        }
        .padding(.vertical, 4)
    }
    
    private var shareButton: some View {
        Button {
            let image = app.shareCardImage()
            let sheet = UIActivityViewControllerRepresentable(activityItems: [image])
            sheet.present()
        } label: {
            Label("Share Your Progress", systemImage: "square.and.arrow.up")
                .font(.headline.weight(.bold))
                .padding()
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.3), lineWidth: 1))
        }
        .foregroundColor(.white)
    }
}

#Preview {
    NavigationStack {
        HomeView()
            .environmentObject(AppViewModel())
    }
}
