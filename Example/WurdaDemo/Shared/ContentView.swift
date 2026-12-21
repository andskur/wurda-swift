import SwiftUI
import Wurda

struct ContentView: View {
    @StateObject private var store = DemoStore()
    @State private var selectedEntryId: String = "gem-pro/wulfaz-1"

    var body: some View {
        Group {
            if let wurda = store.wurda {
                TabView {
                    SearchView(wurda: wurda, selectedEntryId: $selectedEntryId)
                        .tabItem { Label("Search", systemImage: "magnifyingglass") }
                    EntryView(wurda: wurda, entryId: $selectedEntryId)
                        .tabItem { Label("Entry", systemImage: "book") }
                    RunesView(wurda: wurda)
                        .tabItem { Label("Runes", systemImage: "character.textbox") }
                    NameView(wurda: wurda)
                        .tabItem { Label("Name", systemImage: "person.text.rectangle") }
                }
            } else {
                VStack(spacing: 12) {
                    Text("Wurda Demo")
                        .font(.title2.bold())
                    Text(store.loadError ?? "Loading packs...")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                    Button("Retry") {
                        store.loadPacks()
                    }
                }
                .padding()
            }
        }
    }
}

struct SearchView: View {
    let wurda: Wurda
    @Binding var selectedEntryId: String
    @State private var query: String = "wolf"
    @State private var hits: [SearchHit] = []
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        TextField("Search Proto-Germanic or English", text: $query)
                            .onSubmit { runSearch() }
                        Button("Search") { runSearch() }
                    }
                }
                if let errorMessage {
                    Section { Text(errorMessage).foregroundStyle(.red) }
                }
                Section("Results") {
                    ForEach(hits, id: \.entryId) { hit in
                        Button {
                            selectedEntryId = hit.entryId
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(hit.lemma).font(.headline)
                                    Spacer()
                                    Text(hit.label.kind.rawValue)
                                        .font(.caption)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.secondary.opacity(0.15))
                                        .clipShape(Capsule())
                                }
                                Text(hit.glossPreview)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle("Search")
            .onAppear {
                if hits.isEmpty { runSearch() }
            }
        }
    }

    private func runSearch() {
        do {
            let result = try wurda.search(SearchRequest(query: query, language: "gem-pro", mode: .auto, limit: 20, typos: true))
            hits = result.hits
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct EntryView: View {
    let wurda: Wurda
    @Binding var entryId: String
    @State private var detail: EntryDetail?
    @State private var paradigm: ParadigmResult?
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            List {
                if let errorMessage {
                    Text(errorMessage).foregroundStyle(.red)
                }
                if let detail {
                    Section("Lemma") {
                        HStack {
                            Text(detail.lemma).font(.title2.bold())
                            Spacer()
                            Text(detail.label.kind.rawValue)
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.secondary.opacity(0.15))
                                .clipShape(Capsule())
                        }
                        if let runes = detail.runes {
                            Text(runes.text).font(.title3)
                        }
                        ForEach(detail.senses, id: \.id) { sense in
                            Text(sense.glosses.map(\.text).joined(separator: "; "))
                        }
                    }
                    if let paradigm, !paradigm.rows.isEmpty {
                        Section("Forms") {
                            ForEach(paradigm.rows, id: \.slot) { row in
                                HStack {
                                    Text(row.slot).font(.caption).foregroundStyle(.secondary)
                                    Spacer()
                                    Text(row.forms.map(\.form).joined(separator: ", "))
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Entry")
            .onAppear { loadEntry() }
            .onChange(of: entryId) { _ in loadEntry() }
        }
    }

    private func loadEntry() {
        do {
            let res = try wurda.entry(EntryRequest(idOrLemma: entryId, withRunes: true))
            switch res {
            case .found(let found):
                detail = found
                paradigm = try? wurda.paradigm(found.id)
                errorMessage = nil
            case .ambiguous(let summaries):
                detail = nil
                paradigm = nil
                errorMessage = "Ambiguous lemma: " + summaries.map(\.id).joined(separator: ", ")
            case .unknown:
                detail = nil
                paradigm = nil
                errorMessage = "Unsupported entry result"
            }
        } catch {
            detail = nil
            paradigm = nil
            errorMessage = error.localizedDescription
        }
    }
}

struct RunesView: View {
    let wurda: Wurda
    @State private var wordInput: String = "wulfaz"
    @State private var runesInput: String = "ᚹᚢᛚᚠᚨᛉ"
    @State private var writeOutput: WriteResult?
    @State private var readOutput: ReadResult?
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Write") {
                    TextField("Word or entry ID", text: $wordInput)
                    Button("Convert to Runes") { runWrite() }
                    if let writeOutput {
                        Text(writeOutput.text).font(.title)
                        Text("Transliteration: \(writeOutput.transliteration)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("Label: \(writeOutput.label.kind.rawValue)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Section("Read") {
                    TextField("Runes", text: $runesInput)
                    Button("Read Runes") { runRead() }
                    if let readOutput {
                        Text("Transliteration: \(readOutput.transliteration)")
                        ForEach(readOutput.words, id: \.runes) { word in
                            ForEach(word.candidates.prefix(5), id: \.text) { cand in
                                HStack {
                                    Text(cand.text)
                                    Spacer()
                                    Text(cand.label.kind.rawValue)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
                if let errorMessage {
                    Section { Text(errorMessage).foregroundStyle(.red) }
                }
            }
            .navigationTitle("Runes")
            .onAppear {
                if writeOutput == nil { runWrite() }
            }
        }
    }

    private func runWrite() {
        do {
            writeOutput = try wurda.write(WriteRequest(textOrId: wordInput))
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func runRead() {
        do {
            readOutput = try wurda.read(ReadRequest(runes: runesInput))
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct NameView: View {
    let wurda: Wurda
    @State private var first: String = "hlewaz"
    @State private var second: String = "gastiz"
    @State private var female: Bool = false
    @State private var result: NameResult?
    @State private var elementCount: (first: Int, second: Int)?
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Elements") {
                    TextField("First element", text: $first)
                    TextField("Second element", text: $second)
                    Toggle("Female form", isOn: $female)
                    Button("Build Name") { runBuildName() }
                    if let elementCount {
                        Text("\(elementCount.first) first elements, \(elementCount.second) second elements available")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                if let errorMessage {
                    Section("Notice") {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }
                if let result {
                    Section("Result") {
                        HStack {
                            Text(result.name).font(.title2.bold())
                            Spacer()
                            Text(result.label.rawValue)
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.secondary.opacity(0.15))
                                .clipShape(Capsule())
                        }
                        Text(result.runes.text).font(.title3)
                        Text("Transliteration: \(result.runes.transliteration)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if let carvedRunes = result.carvedRunes {
                            Text("Carved: \(carvedRunes)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Text("\(result.classLabel) (\(result.gender.rawValue))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if !result.warnings.isEmpty {
                        Section("Warnings") {
                            ForEach(result.warnings, id: \.ruleId) { warning in
                                Text(warning.message)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    if !result.paradigm.isEmpty {
                        Section("Forms") {
                            ForEach(result.paradigm, id: \.slot) { row in
                                HStack {
                                    Text(row.slot).font(.caption).foregroundStyle(.secondary)
                                    Spacer()
                                    Text(row.forms.map(\.form).joined(separator: ", "))
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Name")
            .onAppear {
                if let elements = try? wurda.nameElements() {
                    elementCount = (elements.firstElements.count, elements.secondElements.count)
                }
            }
        }
    }

    private func runBuildName() {
        do {
            result = try wurda.buildName(NameRequest(first: first, second: second, female: female))
            errorMessage = nil
        } catch {
            result = nil
            errorMessage = error.localizedDescription
        }
    }
}
