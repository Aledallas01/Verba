import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Responsum.createdAt, order: .reverse) private var entries: [Responsum]
    @State private var search = ""
    @State private var onlyFavorites = false

    private var filtered: [Responsum] {
        let base = onlyFavorites ? entries.filter(\.isFavorite) : entries
        let query = search.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return base }
        return base.filter {
            $0.title.localizedCaseInsensitiveContains(query)
                || $0.situation.localizedCaseInsensitiveContains(query)
                || $0.latin.localizedCaseInsensitiveContains(query)
                || $0.translation.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    ContentUnavailableView {
                        Label("Nulla ancora", systemImage: "scroll")
                    } description: {
                        Text("Le situazioni che racconti e le frasi latine appariranno qui.")
                    }
                    .foregroundStyle(Theme.marble)
                } else if filtered.isEmpty {
                    ContentUnavailableView.search(text: search)
                } else {
                    list
                }
            }
            .background { ImperialBackground() }
            .navigationTitle("Cronologia")
            .navigationDestination(for: Responsum.self) { entry in
                DetailView(entry: entry)
            }
            .searchable(text: $search, prompt: "Cerca situazioni o frasi")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        withAnimation(.snappy) { onlyFavorites.toggle() }
                    } label: {
                        Image(systemName: onlyFavorites ? "star.fill" : "star")
                            .foregroundStyle(Theme.gold)
                    }
                    .accessibilityLabel(onlyFavorites ? "Mostra tutte" : "Solo preferite")
                }
            }
        }
    }

    private var list: some View {
        List {
            ForEach(filtered) { entry in
                ZStack {
                    NavigationLink(value: entry) { EmptyView() }
                        .opacity(0)
                    HistoryRow(entry: entry)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        withAnimation { context.delete(entry) }
                    } label: {
                        Label("Elimina", systemImage: "trash")
                    }
                }
                .swipeActions(edge: .leading) {
                    Button {
                        withAnimation { entry.isFavorite.toggle() }
                    } label: {
                        Label("Preferita", systemImage: entry.isFavorite ? "star.slash" : "star")
                    }
                    .tint(Theme.gold)
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
}

struct HistoryRow: View {
    let entry: Responsum

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(entry.title.isEmpty ? entry.situation : entry.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.marble)
                    .lineLimit(2)
                Spacer(minLength: 8)
                if entry.isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundStyle(Theme.gold)
                }
                Text(entry.createdAt, format: .relative(presentation: .named))
                    .font(.caption2)
                    .foregroundStyle(Theme.marble.opacity(0.5))
            }

            Text(entry.latin)
                .font(.system(.title3, design: .serif).weight(.semibold))
                .italic()
                .foregroundStyle(Theme.goldGradient)
                .lineLimit(2)

            Text(entry.pronunciation)
                .font(.caption.weight(.medium))
                .foregroundStyle(Theme.marble.opacity(0.55))
                .lineLimit(1)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 26))
        .contentShape(.rect(cornerRadius: 26))
    }
}
