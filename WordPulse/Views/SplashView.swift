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
