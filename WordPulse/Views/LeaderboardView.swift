import SwiftUI

struct LeaderboardView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var app: AppViewModel
    @State private var selectedPeriod: LeaderboardPeriod = .thisWeek
    @State private var entries: [LeaderboardEntry] = []
    @State private var currentUserEntry: LeaderboardEntry?
    @State private var isLoading = true
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                periodSelector
                
                if isLoading {
                    loadingView
                } else {
                    leaderboardContent
                }
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Leaderboard")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        shareCurrentRank()
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .disabled(currentUserEntry == nil)
                }
            }
            .onAppear {
                loadLeaderboard()
            }
            .onChange(of: selectedPeriod) { _ in
                loadLeaderboard()
            }
        }
        .tint(.white)
    }
    
    private var periodSelector: some View {
        HStack(spacing: 0) {
            ForEach(LeaderboardPeriod.allCases, id: \.self) { period in
                Button {
                    selectedPeriod = period
                } label: {
                    Text(period.rawValue)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(selectedPeriod == period ? .black : .white)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(selectedPeriod == period ? .white : .clear)
                        )
                }
            }
        }
        .padding(4)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.1)))
        .padding()
    }
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .controlSize(.large)
                .tint(.white)
            
            Text("Loading rankings...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var leaderboardContent: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                // Current user rank (if not in top 10)
                if let userEntry = currentUserEntry, userEntry.rank > 10 {
                    VStack(spacing: 0) {
                        currentUserCard(userEntry)
                        
                        Divider()
                            .background(Color.white.opacity(0.1))
                            .padding(.vertical, 8)
                        
                        HStack {
                            Text("Top Rankings")
                                .font(.headline.weight(.bold))
                                .foregroundColor(.white)
                            Spacer()
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 8)
                    }
                }
                
                // Top entries
                ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                    leaderboardRow(entry, index: index)
                        .background(entry.isCurrentUser ? Color.blue.opacity(0.1) : Color.clear)
                }
            }
            .padding(.bottom)
        }
    }
    
    private func currentUserCard(_ entry: LeaderboardEntry) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("Your Ranking")
                    .font(.headline.weight(.bold))
                    .foregroundColor(.white)
                Spacer()
            }
            .padding(.horizontal)
            
            HStack(spacing: 16) {
                VStack {
                    Text("#\(entry.rank)")
                        .font(.title2.weight(.bold))
                        .foregroundColor(.blue)
                    Text("Rank")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(width: 60)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("@\(entry.username)")
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.white)
                    
                    HStack {
                        Text("\(entry.score) points")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("•")
                            .foregroundColor(.secondary)
                        
                        Text("\(entry.streak) day streak")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                Button {
                    shareCurrentRank()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
            .padding()
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.05)))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.blue.opacity(0.3), lineWidth: 1)
            )
            .padding(.horizontal)
        }
    }
    
    private func leaderboardRow(_ entry: LeaderboardEntry, index: Int) -> some View {
        HStack(spacing: 16) {
            // Rank with medal for top 3
            ZStack {
                if entry.rank <= 3 {
                    rankMedal(entry.rank)
                } else {
                    Text("#\(entry.rank)")
                        .font(.headline.weight(.bold))
                        .foregroundColor(.white)
                        .frame(width: 40)
                }
            }
            .frame(width: 50)
            
            // User info
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text("@\(entry.username)")
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.white)
                    
                    if entry.isCurrentUser {
                        Text("(You)")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.blue)
                    }
                }
                
                HStack {
                    Text("\(entry.score) pts")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("•")
                        .foregroundColor(.secondary)
                    
                    Text("\(entry.streak) day streak")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Score change indicator (mock for now)
            if index < 5 {
                VStack {
                    Image(systemName: "arrow.up")
                        .font(.caption)
                        .foregroundColor(.green)
                    Text("+\(Int.random(in: 1...5))")
                        .font(.caption2)
                        .foregroundColor(.green)
                }
            }
        }
        .padding()
        .background(entry.isCurrentUser ? Color.blue.opacity(0.1) : Color.clear)
    }
    
    private func rankMedal(_ rank: Int) -> some View {
        let medal = rank == 1 ? "🥇" : rank == 2 ? "🥈" : "🥉"
        return Text(medal)
            .font(.title2)
    }
    
    private func loadLeaderboard() {
        isLoading = true
        
        // Mock implementation - replace with real API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Generate mock data
            let mockEntries = generateMockEntries()
            self.entries = Array(mockEntries.prefix(10))
            
            // Find current user in full list
            self.currentUserEntry = mockEntries.first { $0.username.lowercased() == app.profile.username.lowercased() }
            
            // Mark current user in top 10 if present
            if let userIndex = self.entries.firstIndex(where: { $0.username.lowercased() == app.profile.username.lowercased() }) {
                self.entries[userIndex].isCurrentUser = true
                self.currentUserEntry = self.entries[userIndex]
            }
            
            self.isLoading = false
        }
    }
    
    private func generateMockEntries() -> [LeaderboardEntry] {
        var entries = [
            LeaderboardEntry(username: "vocab_master", score: 2847, streak: 45, rank: 1),
            LeaderboardEntry(username: "word_wizard", score: 2654, streak: 38, rank: 2),
            LeaderboardEntry(username: "daily_learner", score: 2398, streak: 42, rank: 3),
            LeaderboardEntry(username: "book_lover", score: 2156, streak: 28, rank: 4),
            LeaderboardEntry(username: "english_ace", score: 1987, streak: 35, rank: 5),
            LeaderboardEntry(username: "smart_cookie", score: 1876, streak: 25, rank: 6),
            LeaderboardEntry(username: "brain_power", score: 1743, streak: 31, rank: 7),
            LeaderboardEntry(username: "word_nerd", score: 1654, streak: 22, rank: 8),
            LeaderboardEntry(username: "lexicon_pro", score: 1532, streak: 29, rank: 9),
            LeaderboardEntry(username: "vocab_ninja", score: 1456, streak: 18, rank: 10)
        ]
        
        // Add current user if not already in top 10
        let userInTop10 = entries.contains { $0.username.lowercased() == app.profile.username.lowercased() }
        if !userInTop10 {
            let userRank = Int.random(in: 11...100)
            let userEntry = LeaderboardEntry(
                username: app.profile.username,
                score: app.profile.score,
                streak: app.profile.streakDays,
                rank: userRank,
                isCurrentUser: true
            )
            entries.append(userEntry)
        }
        
        return entries
    }
    
    private func shareCurrentRank() {
        guard let userEntry = currentUserEntry else { return }
        
        let shareCard = ShareCard(
            type: .rank,
            title: "🏆 LEADERBOARD RANKING!",
            subtitle: "Check out my WordPulse progress!",
            mainValue: "#\(userEntry.rank)",
            secondaryValue: "\(userEntry.score) points • \(userEntry.streak) day streak",
            username: userEntry.username
        )
        
        let image = app.generateShareImage(for: shareCard)
        let sheet = UIActivityViewControllerRepresentable(activityItems: [image])
        sheet.present()
    }
}

#Preview {
    NavigationStack {
        LeaderboardView()
            .environmentObject(AppViewModel())
    }
}
