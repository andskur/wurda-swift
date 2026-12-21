import SwiftUI
import Wurda

@main
struct WurdaDemoWatchApp: App {
    @StateObject private var store = DemoStore()

    var body: some Scene {
        WindowGroup {
            if let wurda = store.wurda {
                TabView {
                    WatchSearchView(wurda: wurda)
                    WatchRunesView(wurda: wurda)
                }
            } else {
                Text(store.loadError ?? "Missing packs")
                    .font(.caption)
                    .padding()
            }
        }
    }
}

struct WatchSearchView: View {
    let wurda: Wurda
    @State private var query = "wolf"
    @State private var hits: [SearchHit] = []

    var body: some View {
        List {
            TextField("Search", text: $query)
                .onSubmit {
                    hits = (try? wurda.search(SearchRequest(query: query, limit: 5)))?.hits ?? []
                }
            ForEach(hits, id: \.entryId) { hit in
                VStack(alignment: .leading) {
                    Text(hit.lemma).font(.headline)
                    Text(hit.glossPreview).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .onAppear {
            if hits.isEmpty {
                hits = (try? wurda.search(SearchRequest(query: query, limit: 5)))?.hits ?? []
            }
        }
    }
}

struct WatchRunesView: View {
    let wurda: Wurda
    @State private var word = "wulfaz"
    @State private var runes = ""

    var body: some View {
        VStack(spacing: 8) {
            TextField("Word", text: $word)
                .onSubmit {
                    runes = (try? wurda.write(WriteRequest(textOrId: word)))?.text ?? ""
                }
            Text(runes)
                .font(.title3)
        }
        .padding()
        .onAppear {
            if runes.isEmpty {
                runes = (try? wurda.write(WriteRequest(textOrId: word)))?.text ?? ""
            }
        }
    }
}
