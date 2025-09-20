import SwiftUI
import FirebaseCore
import GoogleSignIn

@main
struct WordPulseApp: App {
    @StateObject private var appViewModel = AppViewModel()
    
    init() {
        // Configure Firebase (will gracefully fail if GoogleService-Info.plist missing)
        if let plistPath = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") {
            FirebaseApp.configure()
        } else {
            print("⚠️ GoogleService-Info.plist not found. Using mock services.")
        }
        
        // Configure Google Sign In
        if let clientID = getFirebaseClientID() {
            guard let config = GIDConfiguration(clientID: clientID) else { return }
            GIDSignIn.sharedInstance.configuration = config
        }
    }
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appViewModel)
                .onAppear {
                    appViewModel.bootstrap()
                }
                .onOpenURL { url in
                    GIDSignIn.sharedInstance.handle(url)
                }
        }
    }
    
    private func getFirebaseClientID() -> String? {
        guard let plistPath = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
              let plist = NSDictionary(contentsOfFile: plistPath) else { return nil }
        return plist["CLIENT_ID"] as? String
    }
}

struct RootView: View {
    @EnvironmentObject var app: AppViewModel
    @State private var showSplash = true

    var body: some View {
        ZStack {
            if showSplash {
                SplashView()
                    .transition(.opacity)
            } else {
                HomeView()
                    .environmentObject(app)
                    .preferredColorScheme(app.isDarkModeEnabled ? .dark : .light)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.easeOut(duration: 0.5)) {
                    showSplash = false
                }
            }
        }
    }
}
