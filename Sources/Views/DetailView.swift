import SwiftUI
import SwiftData

struct DetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Bindable var entry: Responsum
    @State private var confirmDelete = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    SectionLabel("Situatio")
                    Text(entry.title.isEmpty ? "La situazione" : entry.title)
                        .font(.system(.title2, design: .serif).weight(.bold))
                        .foregroundStyle(Theme.marble)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(entry.situation)
                        .font(.callout)
                        .foregroundStyle(Theme.marble.opacity(0.75))
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                    HStack(spacing: 6) {
                        Image(systemName: "calendar")
                        Text(entry.createdAt, format: .dateTime.day().month(.wide).year().hour().minute())
                    }
                    .font(.caption)
                    .foregroundStyle(Theme.marble.opacity(0.5))
                }
                .padding(22)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassEffect(.regular, in: .rect(cornerRadius: 28))

                ResponsumCard(entry: entry)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .padding(.bottom, 40)
        }
        .background { ImperialBackground() }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    withAnimation(.bouncy) { entry.isFavorite.toggle() }
                } label: {
                    Image(systemName: entry.isFavorite ? "star.fill" : "star")
                        .foregroundStyle(Theme.gold)
                        .contentTransition(.symbolEffect(.replace))
                }
                .accessibilityLabel(entry.isFavorite ? "Rimuovi dalle preferite" : "Aggiungi alle preferite")
                .sensoryFeedback(.selection, trigger: entry.isFavorite)

                Button(role: .destructive) {
                    confirmDelete = true
                } label: {
                    Image(systemName: "trash")
                }
                .accessibilityLabel("Elimina")
            }
        }
        .confirmationDialog("Eliminare questa frase dalla cronologia?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Elimina", role: .destructive) {
                dismiss()
                Task {
                    try? await Task.sleep(for: .milliseconds(450))
                    context.delete(entry)
                }
            }
            Button("Annulla", role: .cancel) {}
        }
    }
}
