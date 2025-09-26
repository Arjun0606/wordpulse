import SwiftUI

struct ResultsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var app: AppViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()
                
                // Result animation
                VStack(spacing: 16) {
                    if app.lastAnswerCorrect {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.green)
                        
                        Text("Correct!")
                            .font(.largeTitle.weight(.heavy))
                            .foregroundColor(.green)
                        
                        Text("+10 points")
                            .font(.title2.weight(.semibold))
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.red)
                        
                        Text("Incorrect")
                            .font(.largeTitle.weight(.heavy))
                            .foregroundColor(.red)
                    }
                }
                
                // Current stats
                VStack(spacing: 12) {
                    HStack {
                        VStack {
                            Text("Score")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(app.profile.score)")
                                .font(.title.weight(.bold))
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        VStack {
                            Text("Streak")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(app.profile.streakDays)")
                                .font(.title.weight(.bold))
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        VStack {
                            Text("Today")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(min(app.currentIndex, 3))/3")
                                .font(.title.weight(.bold))
                                .foregroundColor(.white)
                        }
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.06)))
                }
                
                Spacer()
                
                // Continue button
                Button {
                    if app.dailyStatus == .completed {
                        dismiss()
                    } else {
                        app.nextAfterResult()
                        dismiss()
                    }
                } label: {
                    Text(buttonText)
                        .font(.headline.weight(.bold))
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 14).fill(buttonColor))
                        .foregroundColor(.black)
                }
            }
            .padding()
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .tint(.white)
    }
    
    private var buttonText: String {
        if app.dailyStatus == .completed {
            return "All Done! Come Back Tomorrow"
        } else {
            return "Next Challenge"
        }
    }
    
    private var buttonColor: Color {
        app.dailyStatus == .completed ? Color.green : Color.white
    }
}

#Preview {
    ResultsView()
        .environmentObject(AppViewModel())
}
