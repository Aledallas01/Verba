import SwiftUI
import UIKit

/// La scheda con la frase latina, la pronuncia e tutte le informazioni.
struct ResponsumCard: View {
    let entry: Responsum
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(alignment: .firstTextBaseline) {
                SectionLabel("Responsum")
                Spacer()
                if !entry.tone.isEmpty {
                    Text(entry.tone)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Theme.goldLight)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .glassEffect(.regular.tint(Theme.gold.opacity(0.25)), in: .capsule)
                }
            }

            Text(entry.latin)
                .font(.system(size: 32, weight: .semibold, design: .serif))
                .italic()
                .foregroundStyle(Theme.goldGradient)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)

            Ornament()

            VStack(alignment: .leading, spacing: 10) {
                SectionLabel("Come si dice")
                HStack(alignment: .center, spacing: 14) {
                    Text(entry.pronunciation)
                        .font(.system(.title3, design: .rounded).weight(.semibold))
                        .foregroundStyle(Theme.marble)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button {
                        Speaker.shared.speak(entry.latin)
                    } label: {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.body.weight(.semibold))
                            .frame(width: 28, height: 28)
                    }
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .accessibilityLabel("Ascolta la pronuncia")
                }
            }

            InfoBlock(label: "Traduzione", text: "«\(entry.translation)»", serif: true)
            InfoBlock(label: "Perché funziona", text: entry.meaning)
            InfoBlock(label: "Fonte", text: entry.source)

            GlassEffectContainer(spacing: 12) {
                HStack(spacing: 12) {
                    Button {
                        UIPasteboard.general.string = entry.shareText
                        withAnimation(.snappy) { copied = true }
                        Task {
                            try? await Task.sleep(for: .seconds(1.6))
                            withAnimation(.snappy) { copied = false }
                        }
                    } label: {
                        Label(copied ? "Copiata" : "Copia", systemImage: copied ? "checkmark" : "doc.on.doc")
                            .contentTransition(.symbolEffect(.replace))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glass)
                    .sensoryFeedback(.success, trigger: copied) { _, new in new }

                    ShareLink(item: entry.shareText) {
                        Label("Condividi", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glass)
                }
                .controlSize(.large)
                .foregroundStyle(Theme.marble)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassEffect(.regular.tint(Theme.wine.opacity(0.22)), in: .rect(cornerRadius: 34))
    }
}

struct InfoBlock: View {
    let label: String
    let text: String
    var serif: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionLabel(label)
            Text(text)
                .font(serif ? .system(.body, design: .serif).italic() : .callout)
                .foregroundStyle(Theme.marble.opacity(serif ? 0.95 : 0.8))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
