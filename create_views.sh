#!/bin/bash

# Create SplashView.swift
cat > WordPulse/Views/SplashView.swift << 'EOFILE'
import SwiftUI

struct SplashView: View {
    @State private var appear = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 20) {
                Text("WordPulse")
                    .font(.system(size: 44, weight: .black, design: .rounded))
                    .foregroundStyle(LinearGradient(colors: [.white, .gray], startPoint: .top, endPoint: .bottom))
                    .scaleEffect(appear ? 1.0 : 0.9)
                    .opacity(appear ? 1.0 : 0.0)
                    .animation(.easeOut(duration: 0.8), value: appear)
            }
        }
        .onAppear { appear = true }
        .accessibilityAddTraits(.isHeader)
    }
}
EOFILE

# Create HomeView.swift
cat > WordPulse/Views/HomeView.swift << 'EOFILE'
import SwiftUI

struct HomeView: View {
    @EnvironmentObject var app: AppViewModel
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
                    shareButton
                }
                .padding()
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("")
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
            if app.profile.proActive {
                Text("PRO")
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Color.green.opacity(0.2))
                    .clipShape(Capsule())
            }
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
                            Text("Sign in to save progress")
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
                .background(RoundedRectangle(cornerRadius: 16).fill(Color.yellow.opacity(0.1)))
                .foregroundColor(.white)
            }
        }
    }
    
    private var stats: some View {
        HStack {
            statCard(title: "Score", value: "\(app.profile.score)")
            statCard(title: "Streak", value: "\(app.profile.streakDays)")
        }
    }
    
    private func statCard(title: String, value: String) -> some View {
        VStack(alignment: .leading) {
            Text(title).font(.caption).foregroundColor(.secondary)
            Text(value).font(.title2.weight(.bold))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.06)))
    }
    
    private var dailyStatusCard: some View {
        HStack {
            Text("Today: Ready to start")
                .font(.headline.weight(.semibold))
            Spacer()
            Text("0/3")
                .font(.headline.monospacedDigit())
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.06)))
        .foregroundColor(.white)
    }
    
    private var startButton: some View {
        Button {
            // TODO: Implement challenge flow
        } label: {
            Text("Start Challenge")
                .font(.headline.weight(.bold))
                .padding()
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
                .foregroundColor(.black)
        }
    }
    
    private var shareButton: some View {
        Button {
            let image = app.shareCardImage()
            let sheet = UIActivityViewControllerRepresentable(activityItems: [image])
            sheet.present()
        } label: {
            Label("Share Streak", systemImage: "square.and.arrow.up")
                .font(.headline.weight(.bold))
                .padding()
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.3), lineWidth: 1))
        }
        .foregroundColor(.white)
    }
}
EOFILE

# Create SignInView.swift
cat > WordPulse/Views/SignInView.swift << 'EOFILE'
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
EOFILE

echo "Views created successfully!"
