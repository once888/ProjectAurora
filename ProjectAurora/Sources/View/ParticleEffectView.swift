import SwiftUI

/// Renders a burst of animated particles used for celebratory interactions like task completion.
struct ParticleEffectView: View {

    var isActive: Bool
    var center: UnitPoint = UnitPoint(x: 0.12, y: 0.5)
    var palette: [Color] = [
        Color(red: 0.53, green: 0.86, blue: 0.99),
        Color(red: 0.93, green: 0.64, blue: 0.99),
        Color(red: 0.62, green: 0.87, blue: 0.76),
        Color(red: 0.99, green: 0.82, blue: 0.58),
        Color(red: 0.89, green: 0.97, blue: 0.99)
    ]

    private let lifetime: TimeInterval = 0.75

    @State private var particles: [Particle] = []
    @State private var launchDate: Date = .distantPast

    var body: some View {
        TimelineView(.animation) { timeline in
            let elapsed = timeline.date.timeIntervalSince(launchDate)

            Canvas { context, size in
                guard !particles.isEmpty else { return }

                let anchor = CGPoint(
                    x: center.x * size.width,
                    y: center.y * size.height
                )

                for particle in particles {
                    let progress = min(1.0, max(0.0, elapsed / particle.lifetime))
                    guard progress < 1 else { continue }

                    let travel = particle.speed * CGFloat(progress)
                    let point = CGPoint(
                        x: anchor.x + cos(particle.angle) * travel,
                        y: anchor.y + sin(particle.angle) * travel
                    )

                    let currentSize = particle.size * (1 - CGFloat(progress))
                    let rect = CGRect(
                        x: point.x - currentSize / 2,
                        y: point.y - currentSize / 2,
                        width: currentSize,
                        height: currentSize
                    )

                    var particleContext = context
                    particleContext.opacity = Double(1 - progress)
                    particleContext.fill(Path(ellipseIn: rect), with: .color(particle.color))
                }
            }
            .allowsHitTesting(false)
            .opacity(particles.isEmpty ? 0 : 1)
        }
        .onChange(of: isActive) { newValue in
            if newValue {
                spawnParticles()
            }
        }
    }

    private func spawnParticles() {
        let activationDate = Date()
        launchDate = activationDate
        let count = Int.random(in: 22...30)
        particles = (0..<count).map { _ in
            Particle(
                angle: Double.random(in: 0...(Double.pi * 2)),
                speed: CGFloat.random(in: 90...180),
                size: CGFloat.random(in: 8...16),
                lifetime: lifetime,
                color: palette.randomElement() ?? .white
            )
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + lifetime) {
            if self.launchDate == activationDate {
                self.particles.removeAll()
            }
        }
    }
}

private struct Particle: Identifiable {
    let id = UUID()
    let angle: Double
    let speed: CGFloat
    let size: CGFloat
    let lifetime: TimeInterval
    let color: Color
}

struct ParticleEffectView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            BreathingGradientView()
            ParticleEffectView(isActive: true)
                .frame(width: 200, height: 200)
        }
        .previewLayout(.sizeThatFits)
    }
}
