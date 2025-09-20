import SwiftUI

enum Snapshotter {
    static func snapshot<V: View>(view: V) -> UIImage {
        let controller = UIHostingController(rootView: view)
        let view = controller.view

        let targetSize = CGSize(width: 600, height: 300)
        view?.bounds = CGRect(origin: .zero, size: targetSize)
        view?.backgroundColor = .clear

        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            view?.drawHierarchy(in: controller.view.bounds, afterScreenUpdates: true)
        }
    }
}

struct ShareCardView: View {
    let username: String
    let streak: Int
    let score: Int
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [.black, .gray], startPoint: .topLeading, endPoint: .bottomTrailing)
            VStack(spacing: 10) {
                Text("WordPulse")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                Text("\(username)'s streak is \(streak) days!")
                    .font(.headline).foregroundColor(.white)
                Text("Score \(score)")
                    .font(.headline).foregroundColor(.white.opacity(0.9))
            }
        }
        .frame(width: 600, height: 300)
    }
}

struct UIActivityViewControllerRepresentable: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
    
    func present() {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = scene.windows.first?.rootViewController else { return }
        root.present(makeUIViewController(context: .init()), animated: true)
    }
}
