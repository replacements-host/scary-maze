import SwiftUI

struct StartOverlay: View {
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("SCARY MAZE")
                .font(.system(size: 42, weight: .black))
                .foregroundColor(.white)
                .kerning(4)

            Spacer().frame(height: 16)

            Text("Turn your volume up")
                .font(.subheadline)
                .foregroundColor(Color(white: 0.5))

            Spacer()

            Button(action: onStart) {
                Text("START")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.black)
                    .frame(width: 200, height: 56)
                    .background(Color.white)
                    .cornerRadius(8)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
    }
}
