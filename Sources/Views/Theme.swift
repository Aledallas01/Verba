import SwiftUI

/// Palette "Imperial Noir": nero inchiostro, porpora vinaccia, terracotta pompeiana e oro.
enum Theme {
    static let ink = Color(red: 0.055, green: 0.043, blue: 0.071)
    static let wine = Color(red: 0.33, green: 0.09, blue: 0.19)
    static let plum = Color(red: 0.19, green: 0.07, blue: 0.20)
    static let terracotta = Color(red: 0.72, green: 0.33, blue: 0.20)
    static let gold = Color(red: 0.87, green: 0.69, blue: 0.38)
    static let goldLight = Color(red: 0.98, green: 0.88, blue: 0.67)
    static let marble = Color(red: 0.97, green: 0.95, blue: 0.91)

    static let goldGradient = LinearGradient(
        colors: [goldLight, gold],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

/// Etichetta in maiuscoletto spaziato, stile epigrafe.
struct SectionLabel: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 11, weight: .semibold, design: .serif))
            .tracking(2.4)
            .foregroundStyle(Theme.gold)
    }
}

/// Separatore decorativo con losanga centrale.
struct Ornament: View {
    var body: some View {
        HStack(spacing: 10) {
            Rectangle()
                .fill(LinearGradient(colors: [.clear, Theme.gold.opacity(0.7)], startPoint: .leading, endPoint: .trailing))
                .frame(height: 1)
            Image(systemName: "diamond.fill")
                .font(.system(size: 6))
                .foregroundStyle(Theme.gold)
            Rectangle()
                .fill(LinearGradient(colors: [Theme.gold.opacity(0.7), .clear], startPoint: .leading, endPoint: .trailing))
                .frame(height: 1)
        }
        .accessibilityHidden(true)
    }
}

/// Sfondo animato con mesh gradient, sopra cui vive il Liquid Glass.
struct ImperialBackground: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            mesh(time: t)
        }
        .overlay(alignment: .topTrailing) {
            Text("SPQR")
                .font(.system(size: 140, weight: .black, design: .serif))
                .foregroundStyle(Theme.gold.opacity(0.045))
                .rotationEffect(.degrees(-90), anchor: .center)
                .fixedSize()
                .offset(x: 150, y: 220)
                .accessibilityHidden(true)
        }
        .ignoresSafeArea()
    }

    private func mesh(time t: Double) -> some View {
        let cx = Float(0.5 + 0.18 * sin(t * 0.21))
        let cy = Float(0.45 + 0.12 * cos(t * 0.17))
        let lx = Float(0.25 * (1 + sin(t * 0.13)) * 0.5)
        let ry = Float(0.65 + 0.1 * sin(t * 0.19))

        let points: [SIMD2<Float>] = [
            SIMD2(0, 0), SIMD2(0.5, 0), SIMD2(1, 0),
            SIMD2(0, 0.4 + lx), SIMD2(cx, cy), SIMD2(1, ry),
            SIMD2(0, 1), SIMD2(0.5, 1), SIMD2(1, 1)
        ]
        let colors: [Color] = [
            Theme.ink, Theme.plum, Theme.ink,
            Theme.wine, Theme.terracotta.opacity(0.75), Theme.plum,
            Theme.ink, Theme.gold.opacity(0.45), Theme.wine
        ]
        return MeshGradient(width: 3, height: 3, points: points, colors: colors)
            .overlay(Theme.ink.opacity(0.25))
    }
}
