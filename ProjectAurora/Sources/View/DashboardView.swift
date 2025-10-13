import SwiftUI
#if os(iOS)
import CoreMotion
#endif

/// Dashboard that showcases progress cards with a gyroscope-driven parallax effect.
struct DashboardView: View {

    @StateObject private var motionManager = DeviceMotionManager()

    var body: some View {
        ZStack {
            BreathingGradientView()

            VStack(spacing: 32) {
                Text("Dev Diary Dashboard")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.92))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 28)
                    .padding(.top, 36)

                Spacer()

                parallaxCard
                    .padding(.horizontal, 28)

                Spacer()
            }
        }
    }

    private var parallaxCard: some View {
        GeometryReader { proxy in
            let roll = motionManager.roll.clamped(to: -0.6...0.6)
            let pitch = motionManager.pitch.clamped(to: -0.6...0.6)
            let rotationX = Angle(degrees: pitch * -12)
            let rotationY = Angle(degrees: roll * 12)
            let shadowOffset = CGSize(width: roll * -24, height: pitch * -24)
            let highlightShift = CGSize(width: roll * 60, height: pitch * 60)

            ZStack {
                RoundedRectangle(cornerRadius: 36, style: .continuous)
                    .fill(Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 36, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.32),
                                        Color.white.opacity(0.05)
                                    ],
                                    startPoint: UnitPoint(x: 0.5 + highlightShift.width / proxy.size.width, y: 0),
                                    endPoint: UnitPoint(x: 0.5 - highlightShift.width / proxy.size.width, y: 1)
                                ),
                                lineWidth: 1.6
                            )
                    )
                    .shadow(color: Color.black.opacity(0.45), radius: 30, x: shadowOffset.width, y: shadowOffset.height)

                VStack(spacing: 18) {
                    HStack(spacing: 16) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 28, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.white.opacity(0.86))
                        Spacer()
                        Text("This Week")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.white.opacity(0.6))
                    }

                    VStack(spacing: 6) {
                        Text("12")
                            .font(.system(size: 72, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.white)
                        Text("Entries captured")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundStyle(Color.white.opacity(0.65))
                    }

                    Capsule()
                        .fill(Color.white.opacity(0.12))
                        .frame(height: 6)
                        .overlay(alignment: .leading) {
                            Capsule()
                                .fill(Color(red: 0.53, green: 0.86, blue: 0.99))
                                .frame(width: proxy.size.width * 0.62)
                                .shadow(color: Color.white.opacity(0.6), radius: 10, x: 0, y: 0)
                        }

                    Text("Word count up 24% vs last week，保持这个节奏。")
                        .font(.system(size: 15, weight: .regular, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.58))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)

                    Text("累计 3.1k 字 · 标签 #debug 占比最高")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.6))
                }
                .padding(32)
                .background(
                    RoundedRectangle(cornerRadius: 36, style: .continuous)
                        .fill(Color.white.opacity(0.02))
                        .blur(radius: 30)
                        .offset(x: highlightShift.width * 0.06, y: highlightShift.height * 0.06)
                )
            }
            .rotation3DEffect(rotationX, axis: (x: 1, y: 0, z: 0))
            .rotation3DEffect(rotationY, axis: (x: 0, y: 1, z: 0))
            .animation(.interpolatingSpring(stiffness: 120, damping: 16), value: rotationX)
            .animation(.interpolatingSpring(stiffness: 120, damping: 16), value: rotationY)
        }
        .frame(height: 320)
    }
}

private final class DeviceMotionManager: ObservableObject {
#if os(iOS)
    private let motionManager = CMMotionManager()
#endif

    @Published var roll: Double = 0
    @Published var pitch: Double = 0

    init() {
        start()
    }

    deinit {
#if os(iOS)
        motionManager.stopDeviceMotionUpdates()
#endif
    }

    private func start() {
#if os(iOS)
        guard motionManager.isDeviceMotionAvailable else { return }
        motionManager.deviceMotionUpdateInterval = 1.0 / 60.0
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let motion else { return }
            self?.roll = motion.attitude.roll
            self?.pitch = motion.attitude.pitch
        }
#endif
    }
}

private extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        min(max(self, range.lowerBound), range.upperBound)
    }
}

struct DashboardView_Previews: PreviewProvider {
    static var previews: some View {
        DashboardView()
            .preferredColorScheme(.dark)
    }
}
