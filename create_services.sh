#!/bin/bash

# Create PersistenceService.swift
cat > WordPulse/Services/PersistenceService.swift << 'EOFILE'
import Foundation

protocol PersistenceServiceProtocol {
    func save<T: Codable>(_ value: T, key: String)
    func load<T: Codable>(_ type: T.Type, key: String) -> T?
    func remove(key: String)
}

final class PersistenceService: PersistenceServiceProtocol {
    private let defaults = UserDefaults.standard

    func save<T: Codable>(_ value: T, key: String) {
        do {
            let data = try JSONEncoder().encode(value)
            defaults.set(data, forKey: key)
        } catch {
            print("[Persistence] save error for key=\(key): \(error)")
        }
    }

    func load<T: Codable>(_ type: T.Type, key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            print("[Persistence] load error for key=\(key): \(error)")
            return nil
        }
    }

    func remove(key: String) {
        defaults.removeObject(forKey: key)
    }
}

enum PersistKeys {
    static let userProfile = "wp.user.profile"
    static let dailyState = "wp.daily.state"
    static let dailyDate = "wp.daily.date"
    static let currentIndex = "wp.daily.currentIndex"
    static let adUnlockedDate = "wp.ads.unlocked.date"
    static let config = "wp.daily.config"
    static let wordProgress = "wp.word.progress"
    static let extraLives = "wp.iap.extraLives"
    static let proActive = "wp.iap.proActive"
}
EOFILE

# Create AuthManager.swift with simplified version
cat > WordPulse/Services/AuthManager.swift << 'EOFILE'
import Foundation
import FirebaseAuth
import AuthenticationServices
import GoogleSignIn
import SwiftUI

protocol AuthManagerProtocol: ObservableObject {
    var user: User? { get }
    var isSignedIn: Bool { get }
    var isAnonymous: Bool { get }
    
    func signInAnonymously()
    func signInWithApple()
    func signInWithGoogle()
    func signOut()
}

final class AuthManager: NSObject, AuthManagerProtocol {
    @Published var user: User?
    @Published var isSignedIn = false
    @Published var isAnonymous = false
    
    override init() {
        super.init()
        
        // Check if Firebase is configured
        if FirebaseApp.app() != nil {
            user = Auth.auth().currentUser
            isSignedIn = user != nil
            isAnonymous = user?.isAnonymous ?? false
            
            Auth.auth().addStateDidChangeListener { [weak self] _, user in
                DispatchQueue.main.async {
                    self?.user = user
                    self?.isSignedIn = user != nil
                    self?.isAnonymous = user?.isAnonymous ?? false
                }
            }
        } else {
            // Mock for development without Firebase
            signInAnonymously()
        }
    }
    
    func signInAnonymously() {
        guard FirebaseApp.app() != nil else {
            // Mock anonymous user
            DispatchQueue.main.async {
                self.isSignedIn = true
                self.isAnonymous = true
            }
            return
        }
        
        Auth.auth().signInAnonymously { [weak self] result, error in
            if let error = error {
                print("Anonymous sign in failed: \(error)")
            }
        }
    }
    
    func signInWithApple() {
        guard FirebaseApp.app() != nil else {
            print("⚠️ Firebase not configured. Apple Sign In skipped.")
            return
        }
        
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()
    }
    
    func signInWithGoogle() {
        guard FirebaseApp.app() != nil else {
            print("⚠️ Firebase not configured. Google Sign In skipped.")
            return
        }
        
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            return
        }
        
        GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController) { [weak self] result, error in
            if let error = error {
                print("Google Sign In failed: \(error)")
                return
            }
            
            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString else { return }
            
            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: user.accessToken.tokenString
            )
            
            // Link with anonymous if exists
            if let currentUser = Auth.auth().currentUser, currentUser.isAnonymous {
                currentUser.link(with: credential) { result, error in
                    if let error = error {
                        print("Account linking failed: \(error)")
                    }
                }
            } else {
                Auth.auth().signIn(with: credential) { result, error in
                    if let error = error {
                        print("Google Sign In to Firebase failed: \(error)")
                    }
                }
            }
        }
    }
    
    func signOut() {
        guard FirebaseApp.app() != nil else {
            DispatchQueue.main.async {
                self.isSignedIn = false
                self.isAnonymous = false
                self.user = nil
            }
            return
        }
        
        try? Auth.auth().signOut()
        GIDSignIn.sharedInstance.signOut()
        signInAnonymously() // Fall back to anonymous
    }
}

// MARK: - Apple Sign In Delegate
extension AuthManager: ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let appleIDToken = appleIDCredential.identityToken,
              let idTokenString = String(data: appleIDToken, encoding: .utf8) else {
            print("Apple Sign In: Failed to get token")
            return
        }
        
        let credential = OAuthProvider.credential(withProviderID: "apple.com",
                                                idToken: idTokenString,
                                                rawNonce: nil)
        
        // Link with anonymous user if exists
        if let currentUser = Auth.auth().currentUser, currentUser.isAnonymous {
            currentUser.link(with: credential) { result, error in
                if let error = error {
                    print("Apple Sign In linking failed: \(error)")
                }
            }
        } else {
            Auth.auth().signIn(with: credential) { result, error in
                if let error = error {
                    print("Apple Sign In failed: \(error)")
                }
            }
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        print("Apple Sign In failed: \(error)")
    }
    
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return UIWindow()
        }
        return windowScene.windows.first { $0.isKeyWindow } ?? UIWindow()
    }
}
EOFILE

# Create basic AppViewModel
cat > WordPulse/ViewModels/AppViewModel.swift << 'EOFILE'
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
EOFILE

echo "Core services created successfully!"
