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
