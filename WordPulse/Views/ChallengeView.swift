import SwiftUI

struct ChallengeView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var app: AppViewModel
    @State private var shuffled: [ExampleSentence] = []
    @State private var selection: UUID?
    @State private var showResult = false
    @State private var showDefinition = false
    @State private var showLock = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                if let word = app.currentWord {
                    // Large word display
                    VStack(spacing: 8) {
                        Text(word.word.uppercased())
                            .font(.system(size: 42, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("(\(word.partOfSpeech))")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    
                    Spacer()
                    
                    // Sentence options (no definition shown yet!)
                    VStack(spacing: 16) {
                        ForEach(shuffled) { sentence in
                            sentenceCard(sentence, targetWord: word.word)
                                .onTapGesture {
                                    guard selection == nil else { return }
                                    selectAnswer(sentence, word: word)
                                }
                        }
                    }
                    
                    // Show definition only AFTER answer is selected
                    if showDefinition {
                        VStack(spacing: 12) {
                            HStack {
                                Image(systemName: "lightbulb.fill")
                                Text(word.word.uppercased())
                                    .font(.headline.weight(.bold))
                            }
                            .foregroundColor(.yellow)
                            
                            Text(word.definition)
                                .font(.body)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                        .padding()
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.1)))
                        .transition(.scale.combined(with: .opacity))
                    }
                    
                    Spacer()
                } else {
                    Text("Loading challenge...")
                        .font(.title2)
                        .foregroundColor(.white)
                }
            }
            .padding()
            .background(Color.black.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .principal) {
                    Text("\(min(app.currentIndex + 1, 3))/3")
                        .font(.headline.monospacedDigit())
                        .foregroundColor(.white)
                }
            }
            .onAppear { loadChallenge() }
            .sheet(isPresented: $showResult, onDismiss: {
                if app.dailyStatus == .completed { 
                    dismiss() 
                } else {
                    // Continue to next challenge
                    loadChallenge()
                }
            }) {
                ResultsView()
                    .environmentObject(app)
            }
            .sheet(isPresented: $showLock) {
                LockScreenView()
                    .environmentObject(app)
                    .onDisappear {
                        if app.dailyStatus != .locked {
                            loadChallenge()
                        }
                    }
            }
        }
        .tint(.white)
    }
    
    private func loadChallenge() {
        guard let word = app.currentWord else { return }
        shuffled = word.examples.shuffled()
        selection = nil
        showDefinition = false
        showResult = false
        showLock = false
    }
    
    private func selectAnswer(_ sentence: ExampleSentence, word: Word) {
        selection = sentence.id
        
        // Show definition immediately after selection
        withAnimation(.easeInOut(duration: 0.5)) {
            showDefinition = true
        }
        
        // Process the answer after a brief delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            app.selectSentence(sentence)
            
            if app.dailyStatus == .locked {
                showLock = true
            } else {
                showResult = true
            }
        }
    }
    
    private func sentenceCard(_ sentence: ExampleSentence, targetWord: String) -> some View {
        let isSelected = selection == sentence.id
        let isCorrect = sentence.isCorrect
        
        // Color logic: show result only after selection
        let backgroundColor: Color = {
            guard isSelected else { return Color.white.opacity(0.08) }
            return isCorrect ? Color.green.opacity(0.2) : Color.red.opacity(0.2)
        }()
        
        let borderColor: Color = {
            guard isSelected else { return Color.clear }
            return isCorrect ? Color.green : Color.red
        }()
        
        return VStack(alignment: .leading, spacing: 8) {
            highlightedText(sentence.text, targetWord: targetWord)
                .font(.body)
                .lineLimit(nil)
                .multilineTextAlignment(.leading)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(backgroundColor))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(borderColor, lineWidth: isSelected ? 2 : 0)
        )
        .foregroundColor(.white)
        .disabled(selection != nil)
        .scaleEffect(isSelected ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
    
    private func highlightedText(_ text: String, targetWord: String) -> Text {
        let words = text.components(separatedBy: " ")
        var result = Text("")
        
        for (index, word) in words.enumerated() {
            let cleanWord = word.lowercased().trimmingCharacters(in: .punctuationCharacters)
            let targetClean = targetWord.lowercased()
            
            if cleanWord == targetClean || cleanWord.contains(targetClean) {
                result = result + Text(word).fontWeight(.bold).foregroundColor(.yellow)
            } else {
                result = result + Text(word).foregroundColor(.white)
            }
            
            if index < words.count - 1 {
                result = result + Text(" ")
            }
        }
        
        return result
    }
}

#Preview {
    NavigationStack {
        ChallengeView()
            .environmentObject(AppViewModel())
    }
}
