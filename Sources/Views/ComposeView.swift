import SwiftUI
import SwiftData

struct ComposeView: View {
    @Environment(\.modelContext) private var context
    @State private var generator = LatinGenerator()
    @State private var situation = ""
    @State private var tone: Tone = .elegante
    @State private var result: Responsum?
    @FocusState private var editorFocused: Bool

    private static let examples = [
        "La prof aveva promesso di non interrogare e invece mi ha chiamato",
        "Il mio amico arriva sempre in ritardo",
        "Mia sorella mi ha rubato le cuffie",
        "Mi hanno dato la colpa di una cosa che non ho fatto",
        "Ho preso 4 in matematica ma il compagno che ha copiato 8",
        "Il mio capo si prende il merito del mio lavoro"
    ]

    private var trimmed: String {
        situation.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 26) {
                        header

                        if let message = generator.unavailableMessage {
                            NoticeCard(symbol: "apple.intelligence", text: message)
                        }

                        editor
                        examples
                        tonePicker
                        generateButton

                        if let error = generator.errorMessage {
                            NoticeCard(symbol: "exclamationmark.triangle", text: error)
                                .transition(.blurReplace)
                        }

                        if generator.isGenerating {
                            ThinkingCard()
                                .transition(.blurReplace)
                        } else if let result {
                            VStack(spacing: 14) {
                                ResponsumCard(entry: result)
                                Button {
                                    Task { await runGeneration() }
                                } label: {
                                    Label("Un'altra frase", systemImage: "arrow.triangle.2.circlepath")
                                        .font(.subheadline.weight(.semibold))
                                        .padding(.horizontal, 6)
                                }
                                .buttonStyle(.glass)
                                .foregroundStyle(Theme.goldLight)
                                .disabled(trimmed.isEmpty)
                            }
                            .id("result")
                            .transition(.asymmetric(
                                insertion: .scale(scale: 0.92).combined(with: .opacity),
                                removal: .opacity
                            ))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 48)
                }
                .scrollDismissesKeyboard(.interactively)
                .background { ImperialBackground() }
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button("Fatto") { editorFocused = false }
                    }
                }
                .onAppear { generator.refreshAvailability() }
                .onChange(of: result?.persistentModelID) { _, newValue in
                    guard newValue != nil else { return }
                    withAnimation(.smooth) { proxy.scrollTo("result", anchor: .top) }
                }
            }
        }
    }

    // MARK: - Sezioni

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "laurel.leading")
                Text("VERBA")
                    .tracking(6)
                Image(systemName: "laurel.trailing")
            }
            .font(.system(size: 14, weight: .semibold, design: .serif))
            .foregroundStyle(Theme.gold)

            Text("Quid accidit?")
                .font(.system(size: 46, weight: .bold, design: .serif))
                .foregroundStyle(Theme.marble)

            Text("Raccontami cosa è successo: ti darò la frase latina perfetta per rispondere.")
                .font(.callout)
                .foregroundStyle(Theme.marble.opacity(0.65))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 8)
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel("La situazione")
            TextField(
                "Es. La prof aveva promesso di non interrogare oggi… e invece mi ha chiamato alla lavagna.",
                text: $situation,
                axis: .vertical
            )
            .lineLimit(4...9)
            .font(.body)
            .foregroundStyle(Theme.marble)
            .focused($editorFocused)

            HStack {
                Spacer()
                Text("\(trimmed.count) caratteri")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(Theme.marble.opacity(0.4))
                if !situation.isEmpty {
                    Button {
                        withAnimation(.snappy) { situation = "" }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Theme.marble.opacity(0.5))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Cancella")
                }
            }
        }
        .padding(20)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 28))
        .onTapGesture { editorFocused = true }
    }

    private var examples: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel("Ispirazione")
            ScrollView(.horizontal, showsIndicators: false) {
                GlassEffectContainer(spacing: 10) {
                    HStack(spacing: 10) {
                        ForEach(Self.examples, id: \.self) { example in
                            Button {
                                withAnimation(.snappy) { situation = example }
                            } label: {
                                Text(example)
                                    .font(.footnote.weight(.medium))
                                    .foregroundStyle(Theme.marble.opacity(0.9))
                                    .lineLimit(1)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                            }
                            .buttonStyle(.plain)
                            .glassEffect(.regular.interactive(), in: .capsule)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
            .scrollClipDisabled()
        }
    }

    private var tonePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel("Tono")
            GlassEffectContainer(spacing: 8) {
                HStack(spacing: 8) {
                    ForEach(Tone.allCases) { item in
                        let selected = item == tone
                        Button {
                            withAnimation(.bouncy) { tone = item }
                        } label: {
                            VStack(spacing: 6) {
                                Image(systemName: item.symbol)
                                    .font(.system(size: 17, weight: .semibold))
                                    .symbolVariant(selected ? .fill : .none)
                                Text(item.rawValue)
                                    .font(.caption.weight(.semibold))
                            }
                            .foregroundStyle(selected ? Theme.ink : Theme.marble.opacity(0.85))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                        }
                        .buttonStyle(.plain)
                        .glassEffect(
                            selected ? Glass.regular.tint(Theme.gold).interactive() : Glass.regular.interactive(),
                            in: .rect(cornerRadius: 20)
                        )
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: tone)
        }
    }

    private var generateButton: some View {
        Button {
            Task { await generateFromButton() }
        } label: {
            HStack(spacing: 10) {
                if generator.isGenerating {
                    ProgressView()
                        .tint(Theme.ink)
                } else {
                    Image(systemName: "sparkles")
                        .symbolEffect(.bounce, value: result?.persistentModelID)
                }
                Text(generator.isGenerating ? "Consulto gli antichi…" : "Trova la frase latina")
            }
            .font(.headline)
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
        }
        .buttonStyle(.glassProminent)
        .tint(Theme.gold)
        .controlSize(.large)
        .disabled(trimmed.isEmpty || generator.isGenerating || generator.unavailableMessage != nil)
        .sensoryFeedback(.impact(weight: .medium), trigger: generator.isGenerating)
    }

    // MARK: - Azioni

    private func generateFromButton() async {
        editorFocused = false
        await runGeneration()
    }

    private func runGeneration() async {
        let text = trimmed
        guard !text.isEmpty else { return }
        withAnimation(.smooth) { result = nil }
        guard let answer = await generator.generate(situation: text, tone: tone) else { return }
        let entry = Responsum(situation: text, tone: tone, answer: answer)
        context.insert(entry)
        try? context.save()
        withAnimation(.spring(response: 0.55, dampingFraction: 0.82)) {
            result = entry
        }
    }
}

// MARK: - Componenti

struct NoticeCard: View {
    let symbol: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(Theme.gold)
            Text(text)
                .font(.callout)
                .foregroundStyle(Theme.marble.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(18)
        .glassEffect(.regular.tint(Theme.terracotta.opacity(0.25)), in: .rect(cornerRadius: 22))
    }
}

struct ThinkingCard: View {
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 10) {
                Image(systemName: "laurel.leading")
                Image(systemName: "scroll")
                Image(systemName: "laurel.trailing")
            }
            .font(.system(size: 28))
            .foregroundStyle(Theme.goldGradient)
            .symbolEffect(.pulse, options: .repeating)

            Text("Sfoglio Cicerone, Seneca e Orazio…")
                .font(.system(.callout, design: .serif).italic())
                .foregroundStyle(Theme.marble.opacity(0.75))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .glassEffect(.regular.tint(Theme.wine.opacity(0.2)), in: .rect(cornerRadius: 34))
    }
}
