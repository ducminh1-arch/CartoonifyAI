import SwiftUI

public struct ConfettiBurstView: View {
    public let trigger: Int

    @State private var startTime: Date?
    @State private var particles: [Particle] = []

    private struct Particle: Identifiable {
        let id: Int
        let vx: Double
        let vy: Double
        let size: Double
        let color: Color
    }

    public init(trigger: Int) {
        self.trigger = trigger
    }

    public var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: startTime == nil)) { timeline in
            Canvas { context, size in
                guard let startTime else { return }
                let elapsed = timeline.date.timeIntervalSince(startTime)
                guard elapsed >= 0, elapsed <= 1.8 else { return }

                let originX = size.width * 0.5
                let originY = size.height * 0.6
                let gravity = 980.0
                let alpha = max(0.0, min(1.0, 1.0 - (elapsed / 1.8)))

                for p in particles {
                    let x = originX + p.vx * elapsed
                    let y = originY + p.vy * elapsed + 0.5 * gravity * elapsed * elapsed
                    let rect = CGRect(x: x, y: y, width: p.size, height: p.size * 0.65)
                    context.fill(Path(rect), with: .color(p.color.opacity(alpha)))
                }
            }
        }
        .allowsHitTesting(false)
        .onChange(of: trigger) { newValue in
            guard newValue > 0 else { return }
            spawnParticles(seed: newValue)
            startTime = Date()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.85) {
                if trigger == newValue {
                    startTime = nil
                }
            }
        }
    }

    private func spawnParticles(seed: Int) {
        let palette: [Color] = [
            AppTheme.accentCyan,
            AppTheme.accentPink,
            AppTheme.accentGold,
            AppTheme.accentGreen,
            AppTheme.accentPurple,
            .white
        ]
        var generated: [Particle] = []
        for idx in 0..<80 {
            let angleDeg = -90.0 + Double.random(in: -35.0...35.0)
            let rad = angleDeg * Double.pi / 180.0
            let speed = Double.random(in: 420.0...1000.0)
            generated.append(
                Particle(
                    id: idx,
                    vx: cos(rad) * speed,
                    vy: sin(rad) * speed,
                    size: Double.random(in: 7.0...15.0),
                    color: palette[(idx + seed) % palette.count]
                )
            )
        }
        particles = generated
    }
}
