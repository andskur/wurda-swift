import SwiftUI
import Wurda

enum DemoTab: Hashable {
    case search
    case entry
    case runes
    case name
}

struct ContentView: View {
    @StateObject private var store = DemoStore()
    @State private var selectedTab: DemoTab = .search
    @State private var selectedLanguage: String = "gem-pro"
    @State private var selectedEntryId: String = "gem-pro/wulfaz-1"

    var body: some View {
        Group {
            if let wurda = store.wurda, let catalog = store.catalog {
                TabView(selection: $selectedTab) {
                    SearchView(
                        wurda: wurda,
                        catalog: catalog,
                        selectedLanguage: $selectedLanguage,
                        selectedEntryId: $selectedEntryId,
                        selectedTab: $selectedTab
                    )
                    .tabItem { Label("Search", systemImage: "magnifyingglass") }
                    .tag(DemoTab.search)

                    EntryView(
                        wurda: wurda,
                        catalog: catalog,
                        entryId: $selectedEntryId,
                        selectedLanguage: $selectedLanguage
                    )
                    .tabItem { Label("Entry", systemImage: "book") }
                    .tag(DemoTab.entry)

                    RunesView(wurda: wurda, catalog: catalog)
                        .tabItem { Label("Runes", systemImage: "character.textbox") }
                        .tag(DemoTab.runes)

                    NameView(wurda: wurda)
                        .tabItem { Label("Name", systemImage: "person.text.rectangle") }
                        .tag(DemoTab.name)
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
    let catalog: Catalog
    @Binding var selectedLanguage: String
    @Binding var selectedEntryId: String
    @Binding var selectedTab: DemoTab
    @State private var query: String = "wolf"
    @State private var hits: [SearchHit] = []
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            List {
                if catalog.loadedLanguages.count > 1 {
                    Section("Language") {
                        Picker("Language", selection: $selectedLanguage) {
                            ForEach(catalog.loadedLanguages) { lang in
                                Text(lang.name).tag(lang.code)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }
                Section {
                    HStack {
                        TextField("Search word or English gloss", text: $query)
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
                            selectedLanguage = hit.language
                            selectedTab = .entry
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
                                if let sources = hit.label.dictionarySources, !sources.isEmpty {
                                    Text(sources.joined(separator: ", "))
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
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
            .onChange(of: selectedLanguage) { _ in
                runSearch()
            }
        }
    }

    private func runSearch() {
        do {
            let result = try wurda.search(
                SearchRequest(query: query, language: selectedLanguage, mode: .auto, limit: 20, typos: true)
            )
            hits = result.hits
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct EntryView: View {
    let wurda: Wurda
    let catalog: Catalog
    @Binding var entryId: String
    @Binding var selectedLanguage: String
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
                        Text(summaryLine(for: detail))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if let sources = detail.label.dictionarySources, !sources.isEmpty {
                            Text("Dictionary sources: \(sources.joined(separator: ", "))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        if let spellings = detail.otherSpellings, !spellings.isEmpty {
                            Text("Also spelled: \(spellings.joined(separator: ", "))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        if let place = detail.inText, let verse = place.verses.first {
                            Text("In the \(place.text): \(verse)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    if let runes = detail.runes {
                        Section("Runes") {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(runes.text).font(.title3)
                                Text("\(runes.transliteration) (\(runes.label.kind.rawValue))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            if let variants = runes.variants, !variants.isEmpty {
                                ForEach(variants, id: \.pairingId) { variant in
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(variant.scriptName)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                        HStack {
                                            Text(variant.text).font(.body)
                                            Spacer()
                                            Text(variant.transliteration)
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        if let note = catalog.variant(pairingId: variant.pairingId)?.fontNote {
                                            Text(note)
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Section("Senses") {
                        ForEach(Array(detail.senses.enumerated()), id: \.element.id) { index, sense in
                            VStack(alignment: .leading, spacing: 3) {
                                Text("\(index + 1). " + sense.glosses.map(\.text).joined(separator: "; "))
                                let provenance = senseProvenance(for: sense)
                                if !provenance.isEmpty {
                                    Text(provenance)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }

                    ForEach(detail.regional ?? [], id: \.language) { regional in
                        Section("\(regional.placeLabel) (\(regional.languageName))") {
                            ForEach(regional.words, id: \.entry.id) { word in
                                Button {
                                    entryId = word.entry.id
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("\(word.entry.lemma): \(word.entry.glossPreview)")
                                            .font(.headline)
                                        TextFormLines(evidence: word.evidence)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                            if let carved = regional.carvedOn {
                                CarvedSpellingLines(carved: carved)
                            }
                        }
                    }

                    if let evidence = detail.textEvidence {
                        Section("Forms in the texts") {
                            TextFormLines(evidence: evidence)
                        }
                    }

                    if let carvedOn = detail.carvedOn, carvedOn.count > 0 {
                        let periodSuffix: String = {
                            guard carvedOn.vikingAgeCount != nil || carvedOn.medievalCount != nil else { return "" }
                            return " (Viking Age: \(carvedOn.vikingAgeCount ?? 0), Middle Ages: \(carvedOn.medievalCount ?? 0))"
                        }()
                        Section("Carved on: \(carvedOn.count) \(carvedOn.count == 1 ? "inscription" : "inscriptions")\(periodSuffix)") {
                            Text(carvedOn.countNote)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if let carved = carvedOn.carvedSpellings, !carved.isEmpty {
                                Text("Carved: " + carved.map { "\($0.spelling) (\($0.count))" }.joined(separator: ", "))
                                    .font(.caption)
                            }
                            if let computed = carvedOn.computedSpelling {
                                Text("Computed: \(computed.text) \(computed.runes)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            ForEach(carvedOn.sample, id: \.inscriptionId) { item in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.signum).font(.headline)
                                        if let place = item.findPlace {
                                            Text(place).font(.caption).foregroundStyle(.secondary)
                                        }
                                    }
                                    Spacer()
                                    Text(item.tokenRaw).font(.caption)
                                }
                            }
                            Text("Based on the Scandinavian Runic-text Database, Uppsala University (ODbL), https://www.uu.se/institution/nordiska-sprak/forskning/projekt/samnordisk-runtextdatabas")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }

                    if let crossLinks = detail.crossLinks, !crossLinks.isEmpty {
                        Section("Linked Languages") {
                            ForEach(crossLinks, id: \.entryId) { link in
                                Button {
                                    entryId = link.entryId
                                    selectedLanguage = link.language
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(link.lemma).font(.headline)
                                            Text("\(catalog.language(link.language)?.name ?? link.language): \(link.glossPreview)")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Text(link.entryId)
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    if detail.textEvidence == nil, let paradigm, !paradigm.rows.isEmpty {
                        Section(paradigm.text == nil ? "Forms (\(paradigm.label.kind.rawValue))" : "Forms") {
                            ForEach(paradigm.rows, id: \.slot) { row in
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack {
                                        Text(row.slot).font(.caption).foregroundStyle(.secondary)
                                        Spacer()
                                        Text(row.forms.map(\.form).joined(separator: ", "))
                                    }
                                    ForEach(row.forms.filter { $0.label.kind == .attested }, id: \.form) { form in
                                        if let place = form.inText, let verse = place.verses.first {
                                            Text("\(form.form): attested, \(verse)")
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    if detail.language == "non" {
                                        let pairing = catalog.language("non")?.defaultVariant?.pairingId ?? "non.younger-futhark.long-branch"
                                        let runicForms = row.forms.compactMap { form -> String? in
                                            let input = form.runicText ?? form.form
                                            return try? wurda.write(WriteRequest(textOrId: input, pairing: pairing)).text
                                        }
                                        if !runicForms.isEmpty {
                                            Text(runicForms.joined(separator: ", "))
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    let origins = Set(row.forms.map(\.origin)).sorted().joined(separator: ", ")
                                    if !origins.isEmpty {
                                        Text("Origin: \(origins)")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    } else if detail.textEvidence == nil, let reason = paradigm?.noTableReason ?? detail.noTableReason {
                        Section("Forms") {
                            Text("No inflection table: \(reason)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Entry")
            .onAppear { loadEntry() }
            .onChange(of: entryId) { _ in loadEntry() }
        }
    }

    private func summaryLine(for detail: EntryDetail) -> String {
        var parts = [catalog.language(detail.language)?.name ?? detail.language, detail.pos]
        if let gender = detail.gender { parts.append(gender) }
        if let wordClass = detail.`class` { parts.append(wordClass) }
        return parts.joined(separator: ", ")
    }

    private func senseProvenance(for sense: SenseItem) -> String {
        if let sources = sense.label?.dictionarySources, !sources.isEmpty {
            return sources.joined(separator: ", ")
        }
        let glossSources = sense.glosses.compactMap { gloss -> String? in
            if gloss.source.kind == "wiktionary" { return "English Wiktionary" }
            if let work = gloss.source.work { return work }
            return gloss.source.kind
        }
        var seen = Set<String>()
        return glossSources.filter { seen.insert($0).inserted }.joined(separator: ", ")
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
    let catalog: Catalog
    @State private var selectedLanguage: String
    @State private var selectedPairing: String
    @State private var wordInput: String = "wulfaz"
    @State private var runesInput: String = "ᚹᚢᛚᚠᚨᛉ"
    @State private var writeOutput: WriteResult?
    @State private var readOutput: ReadResult?
    @State private var errorMessage: String?

    init(wurda: Wurda, catalog: Catalog) {
        self.wurda = wurda
        self.catalog = catalog
        let firstLang = catalog.languages.first?.code ?? "gem-pro"
        let firstPairing = catalog.languages.first?.defaultVariant?.pairingId ?? "gem-pro.elder-futhark"
        _selectedLanguage = State(initialValue: firstLang)
        _selectedPairing = State(initialValue: firstPairing)
    }

    private var currentVariants: [RuneVariantInfo] {
        catalog.language(selectedLanguage)?.variants ?? []
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Script and Variant") {
                    Picker("Language", selection: $selectedLanguage) {
                        ForEach(catalog.languages) { lang in
                            Text(lang.name).tag(lang.code)
                        }
                    }
                    if currentVariants.count > 1 {
                        Picker("Variant", selection: $selectedPairing) {
                            ForEach(currentVariants) { variant in
                                Text(variant.scriptName).tag(variant.pairingId)
                            }
                        }
                    }
                    if let note = catalog.variant(pairingId: selectedPairing)?.fontNote {
                        Text(note)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else if selectedPairing == "non.medieval-runes" {
                        Text("Medieval (dotted) runes were used c. 1100 to 1500. Inscriptions vary by region.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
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
                        ForEach(writeOutput.warnings, id: \.message) { warning in
                            Text(warning.message)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                if let variants = writeOutput?.variants, !variants.isEmpty {
                    Section("All Variants") {
                        ForEach(variants, id: \.pairingId) { variant in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(variant.scriptName)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                HStack {
                                    Text(variant.text)
                                    Spacer()
                                    Text(variant.transliteration)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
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
            .onChange(of: selectedLanguage) { newLang in
                if let first = catalog.language(newLang)?.defaultVariant {
                    selectedPairing = first.pairingId
                }
                // Swap the example word, unless the person typed their own.
                let examples = [
                    "gem-pro": ("wulfaz", "ᚹᚢᛚᚠᚨᛉ"),
                    "non": ("non/konungr-1", "ᚴᚢᚾᚢᚴᛦ"),
                    "got": ("got/wulfs-1", "𐍅𐌿𐌻𐍆𐍃"),
                    "ang": ("ang/cyning-1", "ᚳᚣᚾᛁᛝ"),
                    "ofs": ("ofs/kening-1", "ᚳᛖᚾᛁᛝ"),
                ]
                if let example = examples[newLang],
                   examples.values.contains(where: { $0.0 == wordInput }) {
                    (wordInput, runesInput) = example
                }
                runWrite()
            }
            .onChange(of: selectedPairing) { _ in
                runWrite()
            }
        }
    }

    private func runWrite() {
        do {
            writeOutput = try wurda.write(WriteRequest(textOrId: wordInput, pairing: selectedPairing))
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func runRead() {
        do {
            readOutput = try wurda.read(ReadRequest(runes: runesInput, pairing: selectedPairing))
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
                Section("Elements (Proto-Germanic only)") {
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

/// How often a word is carved in the loaded inscriptions, and in which spellings.
private struct CarvedSpellingLines: View {
    let carved: CarvedOnSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(carved.count == 1 ? "Carved on 1 inscription" : "Carved on \(carved.count) inscriptions")
                .font(.subheadline)
            if let spellings = carved.carvedSpellings, !spellings.isEmpty {
                Text(spellings.map { "\($0.spelling) (\($0.count))" }.joined(separator: ", "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

/// The forms of a word in medieval texts, with page and line of the edition.
private struct TextFormLines: View {
    let evidence: TextEvidence

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(Array(evidence.forms.enumerated()), id: \.offset) { _, form in
                Text("\(form.form), \(name(of: form.text)) \(form.places.joined(separator: ", "))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func name(of textId: String) -> String {
        evidence.texts.first(where: { $0.id == textId })?.name ?? textId
    }
}
