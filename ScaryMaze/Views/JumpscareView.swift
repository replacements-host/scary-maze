import SwiftUI

struct JumpscareView: View {
    let onRestart: () -> Void
    @State private var showRestartButton = false

    var body: some View {
        ZStack {
            // Black fallback — visible when scare_image hasn't been added to Assets yet.
            Color.black.ignoresSafeArea()

            if UIImage(named: "scare_image") != nil {
                Image("scare_image")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            } else {
                // Placeholder until the real scare image is dropped in.
                Color.red.ignoresSafeArea()
                Text("ADD scare_image\nto Assets.xcassets")
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .font(.headline)
            }

            if showRestartButton {
                VStack {
                    Spacer()
                    Button(action: onRestart) {
                        Text("Play Again")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.black)
                            .frame(width: 200, height: 56)
                            .background(Color.white)
                            .cornerRadius(8)
                    }
                    .padding(.bottom, 80)
                }
                .transition(.opacity)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.easeIn(duration: 0.3)) {
                    showRestartButton = true
                }
            }
        }
    }
}
