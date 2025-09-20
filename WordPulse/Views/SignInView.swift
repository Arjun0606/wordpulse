import SwiftUI

struct SignInView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var app: AppViewModel
    @State private var isLoading = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(spacing: 12) {
                    Text("Welcome to WordPulse")
                        .font(.largeTitle.weight(.bold))
                    Text("Sign in to save your progress and compete on leaderboards")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 40)
                
                Spacer()
                
                VStack(spacing: 16) {
                    Button {
                        isLoading = true
                        app.auth.signInWithApple()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            isLoading = false
                            if !app.auth.isAnonymous {
                                dismiss()
                            }
                        }
                    } label: {
                        HStack {
                            Image(systemName: "applelogo")
                            Text("Continue with Apple")
                                .font(.headline.weight(.semibold))
                        }
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.black)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(isLoading)
                    
                    Button {
                        isLoading = true
                        app.auth.signInWithGoogle()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            isLoading = false
                            if !app.auth.isAnonymous {
                                dismiss()
                            }
                        }
                    } label: {
                        HStack {
                            Image(systemName: "globe")
                            Text("Continue with Google")
                                .font(.headline.weight(.semibold))
                        }
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(isLoading)
                }
                
                if isLoading {
                    ProgressView()
                        .controlSize(.large)
                        .tint(.white)
                }
                
                Spacer()
                
                Button("Continue as Guest") {
                    dismiss()
                }
                .foregroundColor(.secondary)
            }
            .padding()
            .background(Color.black.ignoresSafeArea())
            .foregroundColor(.white)
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .tint(.white)
    }
}
