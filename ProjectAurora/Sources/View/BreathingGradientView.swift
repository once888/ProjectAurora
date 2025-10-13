import SwiftUI

/// Animated gradient backdrop that provides the "breathing" ambience used across the app.
struct BreathingGradientView: View {

    private let colors: [Color] = [
        Color(red: 0.08, green: 0.09, blue: 0.20), // midnight blue
        Color(red: 0.20, green: 0.08, blue: 0.32), // deep purple
        Color(red: 0.07, green: 0.07, blue: 0.10), // space black
        Color(red: 0.16, green: 0.21, blue: 0.38), // twilight indigo
        Color(red: 0.24, green: 0.16, blue: 0.33)  // plum haze
    ]

    @State private var rotation: Double = 0
    @State private var breathing: Bool = false

    var body: some View {
        AngularGradient(
            gradient: Gradient(colors: colors),
            center: .center
        )
        .rotationEffect(.degrees(rotation))
        .scaleEffect(breathing ? 1.08 : 0.98)
        .blur(radius: 50)
        .saturation(1.15)
        .animation(.linear(duration: 20).repeatForever(autoreverses: false), value: rotation)
        .animation(.easeInOut(duration: 12).repeatForever(autoreverses: true), value: breathing)
        .onAppear {
            rotation = 360
            breathing = true
        }
        .ignoresSafeArea()
    }
}

struct BreathingGradientView_Previews: PreviewProvider {
    static var previews: some View {
        BreathingGradientView()
    }
}
