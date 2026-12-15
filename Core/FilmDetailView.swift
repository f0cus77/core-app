import SwiftUI

/// Detail filmu: datum v ČR, „Viděl jsem“ → spoilerová brána, hodnocení na 3 ťuknutí, diskuze, teorie.
struct FilmDetailView: View {
    @EnvironmentObject var store: Store
    let film: Film
    @State private var spoilers = false
    @State private var confirmSeen = false
    @State private var tipping: Film?
    @State private var draft = ""

    private var seen: Bool { store.hasSeen(film) }
    private var released: Bool { film.czRelease <= store.now() }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.gutter) {
                    header
                    PremiereStrip(film: film, now: store.now())
                    if let round = film.tip, !released {
                        tipLine(round)
                    }

                    if seen {
                        RatingPanel(film: film).id("rating")
                    } else {
                        seenPanel
                    }

                    SectionTitle(text: "Diskuze")
                    Picker("Diskuze", selection: $spoilers) {
                        Text("Bez spoilerů").tag(false)
                        Text(seen ? "Se spoilery" : "Se spoilery (zamčeno)").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .id("discussion")

                    if spoilers && !seen {
                        SpoilerGate { confirmSeen = true }
                    } else {
                        discussion
                    }

                    SectionTitle(text: "Teorie", trailing: "\(store.theories(for: film).count) k filmu")
                    theoriesTeaser

                    SectionTitle(text: "Co vidět předtím", trailing: "videa od Torena")
                    FilmVideos(film: film)
                }
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 32)
            }
            .background(Theme.page)
            .scrollDismissesKeyboard(.interactively)
            .task {
                if case .loaded = store.videos {} else { await store.loadVideos() }
                if store.demoScreen == "detail-spoilers" {
                    spoilers = true
                    try? await Task.sleep(for: .milliseconds(300))
                    proxy.scrollTo("discussion", anchor: .top)
                } else if store.demoScreen == "detail-seen" {
                    try? await Task.sleep(for: .milliseconds(300))
                    proxy.scrollTo("rating", anchor: .top)
                }
            }
        }
        .navigationTitle(SeedData.world(film.worldID)?.name ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $tipping) { TipSheet(film: $0) }
        .confirmationDialog("Viděl jsi \(film.title)?", isPresented: $confirmSeen, titleVisibility: .visible) {
            Button(released ? "Ano, viděl" : "Ano, na předpremiéře") {
                withAnimation(Theme.snappy) { store.markSeen(film); spoilers = true }
                Haptics.success()
            }
            Button("Ještě ne", role: .cancel) {}
        } message: {
            Text("Odemkne se diskuze se spoilery a hodnocení. Zpátky to nejde.")
        }
    }

    // MARK: Hlavička filmu

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !released {
                Caption(fill: Theme.spot) {
                    TimelineView(.periodic(from: .now, by: 1)) { ctx in
                        CountdownCaption(release: film.czRelease, now: store.now(ctx.date))
                    }
                }
                .padding(.trailing, 28)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(film.title.uppercased())
                    .font(Theme.display(48, relativeTo: .largeTitle))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text("\(film.venue) · \(Fmt.shortDay(film.czRelease)) \(Fmt.year(film.czRelease))")
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                Text([film.releaseNote, "zdroj \(film.releaseSource)"].compactMap { $0 }.joined(separator: " · "))
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
            }
            .padding(16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.page)
        .clipShape(PanelShape())
        .overlay { PanelShape().strokeBorder(Theme.ink, lineWidth: Theme.line) }
    }

    private func tipLine(_ round: TipRound) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Tipovačka").caps(15, color: Theme.muted)
                if let tip = store.tips[film.id] {
                    Text("Tvůj tip: \(Fmt.millions(tip))").font(.headline).foregroundStyle(Theme.ink)
                } else {
                    Text(round.question).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.ink)
                }
            }
            Spacer()
            Button(store.tips[film.id] == nil ? "Tipnout si" : "Změnit") { Haptics.tap(); tipping = film }
                .secondaryGlass()
        }
        .panel(padding: 14)
    }

    // MARK: Viděl jsem

    private var seenPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Byl jsi v kině?")
                .font(Theme.letter(24, relativeTo: .title3))
                .foregroundStyle(Theme.ink)
            Text("Ťukni po filmu. Odemkne se diskuze se spoilery a hodnocení na 3 ťuknutí.")
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
            PrimaryButton(title: "Viděl jsem") { confirmSeen = true }
                .padding(.top, 4)
        }
        .panel()
    }

    // MARK: Diskuze

    private var discussion: some View {
        VStack(alignment: .leading, spacing: 14) {
            let posts = store.posts(for: film, spoiler: spoilers)
            if posts.isEmpty {
                Text(spoilers ? "Zatím tu nikdo nespoileruje. Buď první." : "Zatím tu nikdo nic nenapsal. Buď první.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
            }
            ForEach(posts) { post in
                VStack(alignment: .leading, spacing: 4) {
                    Bubble {
                        Text(post.text)
                            .font(Theme.letter(19, relativeTo: .body))
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    HStack(spacing: 6) {
                        Text(post.author).font(.caption.weight(.semibold)).foregroundStyle(Theme.ink)
                        if post.sample { SampleTag() }
                    }
                    .padding(.leading, 20)
                }
                .accessibilityElement(children: .combine)
            }
            HStack(spacing: 8) {
                TextField(spoilers ? "Napiš, co tě dostalo…" : "Napiš něco bez spoilerů…", text: $draft, axis: .vertical)
                    .lineLimit(1...4)
                    .font(.body)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .overlay { PanelShape().strokeBorder(Theme.ink, lineWidth: 1) }
                Button {
                    store.addPost(draft, film: film, spoiler: spoilers)
                    draft = ""
                    Haptics.success()
                } label: {
                    Image(systemName: "arrow.up")
                        .font(.headline)
                        .frame(width: 44, height: 44)
                }
                .secondaryGlass()
                .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
                .accessibilityLabel("Odeslat příspěvek")
            }
            Text("Příspěvky se zatím ukládají jen v telefonu.")
                .font(.caption)
                .foregroundStyle(Theme.muted)
        }
        .panel()
    }

    // MARK: Teorie (náhled)

    private var theoriesTeaser: some View {
        NavigationLink(value: Route.theories(film.id)) {
            VStack(alignment: .leading, spacing: 8) {
                let list = store.theories(for: film)
                if let first = list.first {
                    Text(first.isToren ? "Teorie z videa „\(first.torenVideo?.title ?? "")“" : first.text)
                        .font(Theme.letter(19, relativeTo: .body))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                    let open = list.filter { store.resolution($0) == nil }.count
                    HStack {
                        Text("\(list.count) teorie · \(open) otevřené · hlasuj věřím / nevěřím")
                            .font(.caption)
                            .foregroundStyle(Theme.muted)
                        Spacer()
                        Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(Theme.ink)
                    }
                } else {
                    Text("K filmu zatím žádná teorie.")
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted)
                }
            }
            .panel()
            .contentShape(Rectangle())
        }
        .buttonStyle(PressScale())
    }
}

// MARK: - Spoilerová brána

struct SpoilerGate: View {
    let open: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "lock.fill")
                Text("Spoilerová brána").caps(17)
            }
            .foregroundStyle(Theme.ink)
            Text("Tady se mluví o tom, jak film končí. Otevře se, až ťukneš „Viděl jsem“.")
                .font(.subheadline)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            PrimaryButton(title: "Viděl jsem", action: open)
                .padding(.top, 4)
        }
        .panel()
    }
}

// MARK: - Hodnocení na 3 ťuknutí

struct RatingPanel: View {
    @EnvironmentObject var store: Store
    let film: Film

    var body: some View {
        let answers = store.rating(film)
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Hodnocení na 3 ťuknutí").caps(17)
                Spacer()
                Text("\(answers.filter { $0 >= 0 }.count)/3")
                    .font(Theme.display(22, relativeTo: .headline))
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
            }
            ForEach(Array(SeedData.ratingQuestions.enumerated()), id: \.offset) { q, item in
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.question).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.ink)
                    HStack(spacing: Theme.gutter / 2) {
                        ForEach(Array(item.answers.enumerated()), id: \.offset) { a, label in
                            ChoicePanel(title: label, selected: answers[q] == a) {
                                withAnimation(Theme.snappy) { store.rate(film, question: q, answer: a) }
                                if store.ratingDone(film) { Haptics.success() }
                            }
                        }
                    }
                }
            }
            if store.ratingDone(film) {
                Text("Hotovo. " + SeedData.ratingQuestions.enumerated().map { "\($0.element.question): \($0.element.answers[answers[$0.offset]])" }.joined(separator: " · "))
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .panel()
        .animation(Theme.snappy, value: answers)
    }
}
