import SwiftUI

/// Obrazovka Dnes (hero) jako komiksová stránka. Jeden panel = jeden úkol.
/// Hierarchie: 1. panel premiéry s odpočtem, 2. pás premiéry + tipovačka, 3. Toren mluví (video z RSS).
struct TodayView: View {
    @EnvironmentObject var store: Store
    @State private var tipping: Film?
    @State private var pickingWorlds = false
    @State private var path: [Route] = []
    @State private var started = false

    var body: some View {
        NavigationStack(path: $path) {
            ScrollViewReader { proxy in
                ScrollView {
                    content
                        .padding(.horizontal, Theme.margin)
                        .padding(.bottom, 32)
                }
                .scrollIndicators(.hidden)
                .background(Theme.page)
                .refreshable { await store.loadVideos() }
                .task {
                    // Jen při prvním zobrazení (task běží znovu i po návratu z detailu).
                    guard !started else { return }
                    started = true
                    if store.demo {
                        path = store.demoRoute
                        if store.demoScreen == "tip-sheet" { tipping = SeedData.film("avengers-doomsday") }
                        if store.demoScreen == "worlds-sheet" { pickingWorlds = true }
                    }
                    await store.loadVideos()
                    // Screenshoty ze simulátoru: stavy pod zlomem odrolovat do záběru.
                    let target: String? = switch store.demoScreen {
                    case "scrolled", "loading", "error": "video"
                    case "tipped": "tip"
                    default: nil
                    }
                    if let target {
                        try? await Task.sleep(for: .milliseconds(300))
                        proxy.scrollTo(target, anchor: .top)
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { Haptics.tap(); pickingWorlds = true } label: {
                        Text(worldsLabel)
                            .font(.subheadline.weight(.semibold))
                    }
                    .tint(Theme.ink)
                    .accessibilityLabel("Tvoje světy: \(worldsLabel)")
                }
            }
            .navigationTitle("Dnes")
            .navigationBarTitleDisplayMode(.large)
            .coreRoutes()
            .sheet(item: $tipping) { film in TipSheet(film: film) }
            .sheet(isPresented: $pickingWorlds) { WorldsSheet() }
        }
    }

    private var worldsLabel: String {
        let names = SeedData.worlds.filter { store.worldIDs.contains($0.id) }.map(\.name)
        return names.isEmpty ? "Vybrat světy" : names.joined(separator: " · ")
    }

    @ViewBuilder private var content: some View {
        let now = store.now(Date())
        VStack(alignment: .leading, spacing: Theme.gutter) {
            Text(Fmt.longDay(now))
                .caps(17, color: Theme.muted)
                .padding(.top, -6)
                .arrive(0)

            if let film = store.nextPremiere(at: now) {
                NavigationLink(value: Route.film(film.id)) {
                    PremierePanel(film: film, sameDay: store.sameDay(as: film))
                }
                .buttonStyle(PressScale())
                .arrive(1)
                PremiereStrip(film: film, now: now)
                    .arrive(2)
                if let round = film.tip, film.czRelease > now {
                    TipPanel(film: film, round: round, myTip: store.tips[film.id]) { tipping = film }
                        .id("tip")
                        .arrive(3)
                }
            } else {
                EmptyPanel(fallback: store.nextPremiere(at: now, in: SeedData.films)) { pickingWorlds = true }
                    .arrive(1)
            }

            TorenPanel()
                .id("video")
                .arrive(4)

            if let film = store.nextPremiere(at: now) {
                SectionTitle(text: "Co vidět předtím", trailing: "Toren o \(film.title)")
                FilmVideos(film: film)
                    .arrive(5)
            }
        }
    }
}

// MARK: - 1. Panel premiéry

private struct PremierePanel: View {
    @EnvironmentObject var store: Store
    let film: Film
    let sameDay: [Film]

    private var worldName: String { SeedData.worlds.first { $0.id == film.worldID }?.name ?? "" }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Vyprávěcí box s odpočtem, přilepený k levému hornímu rohu panelu.
            Caption(fill: Theme.spot) {
                TimelineView(.periodic(from: .now, by: 1)) { ctx in
                    CountdownCaption(release: film.czRelease, now: store.now(ctx.date))
                }
            }
            .padding(.trailing, 28)

            VStack(alignment: .leading, spacing: 4) {
                Text(film.title.uppercased())
                    .font(Theme.display(52, relativeTo: .largeTitle))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                HStack(alignment: .firstTextBaseline) {
                    Text("\(worldName) · v kinech \(Fmt.shortDay(film.czRelease)) · zdroj \(film.releaseSource)")
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted)
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.ink)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            ForEach(sameDay) { other in
                HStack {
                    Spacer(minLength: 40)
                    Caption {
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Ve stejný den: \(other.title)")
                                .font(Theme.letter(17, relativeTo: .subheadline))
                                .foregroundStyle(Theme.ink)
                            Text([other.releaseNote, "zdroj \(other.releaseSource)"].compactMap { $0 }.joined(separator: " · "))
                                .font(.caption)
                                .foregroundStyle(Theme.muted)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.page)
        .clipShape(PanelShape())
        .overlay { PanelShape().strokeBorder(Theme.ink, lineWidth: Theme.line) }
    }
}

// MARK: - Prázdný stav: ve zvolených světech nic nepremiéruje

private struct EmptyPanel: View {
    @EnvironmentObject var store: Store
    let fallback: Film?
    let addWorlds: () -> Void

    private var names: String {
        SeedData.worlds.filter { store.worldIDs.contains($0.id) }.map(\.name).joined(separator: ", ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Caption(fill: Theme.spot) {
                Text("Mezitím ve tvých světech (\(names))…")
                    .font(Theme.letter(23, relativeTo: .title3))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.trailing, 28)

            VStack(alignment: .leading, spacing: 10) {
                Text("ZATÍM NIC NEPREMIÉRUJE")
                    .font(Theme.display(52, relativeTo: .largeTitle))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Až ohlásí datum v českých kinech, objeví se tady odpočet a tipovačka.")
                    .font(.body)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Button(action: { Haptics.tap(); addWorlds() }) {
                    Text("Přidat světy")
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 34)
                }
                .primaryGlass()
                .controlSize(.large)
                .padding(.top, 8)
            }
            .padding(16)
            .padding(.top, 4)

            if let fallback {
                HStack {
                    Spacer(minLength: 40)
                    Caption {
                        Text("Mezitím v kinech: \(fallback.title) · \(Fmt.shortDay(fallback.czRelease))")
                            .font(Theme.letter(17, relativeTo: .subheadline))
                            .foregroundStyle(Theme.ink)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.page)
        .clipShape(PanelShape())
        .overlay { PanelShape().strokeBorder(Theme.ink, lineWidth: Theme.line) }
    }
}

// MARK: - 2. Tipovačka

private struct TipPanel: View {
    @EnvironmentObject var store: Store
    let film: Film
    let round: TipRound
    let myTip: Int?
    let open: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("Tipovačka").caps(16)
                Spacer(minLength: 8)
                TimelineView(.periodic(from: .now, by: 30)) { ctx in
                    Text("zavírá se za \(Fmt.remaining(film.czRelease.timeIntervalSince(store.now(ctx.date))))")
                        .font(.caption)
                        .foregroundStyle(Theme.muted)
                        .monospacedDigit()
                }
            }

            Text(round.question)
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)

            Text("\(round.comparison) · zdroj \(round.comparisonSource)")
                .font(.footnote)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)

            if let myTip {
                HStack(alignment: .lastTextBaseline) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Tvůj tip").caps(15, color: Theme.muted)
                        Text(Fmt.millions(myTip))
                            .font(Theme.display(44, relativeTo: .title))
                            .foregroundStyle(Theme.ink)
                    }
                    Spacer()
                    Button("Změnit") { Haptics.tap(); open() }
                        .secondaryGlass()
                }
                .padding(.top, 12)

                Text("Skutečnost: [placeholder] · UFD zveřejní po víkendu")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
                    .padding(.top, 6)
            } else {
                Button(action: { Haptics.tap(); open() }) {
                    Text("Tipnout si")
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 34)
                }
                .primaryGlass()
                .controlSize(.large)
                .padding(.top, 10)
            }
        }
        .panel(padding: 14)
    }
}

// MARK: - 3. Toren mluví (nejnovější video z živého RSS)

private struct TorenPanel: View {
    @EnvironmentObject var store: Store

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                Caption {
                    Text("Mezitím u Torena…")
                        .font(Theme.letter(19, relativeTo: .headline))
                        .foregroundStyle(Theme.ink)
                }
                Spacer()
                Link(destination: SeedData.channelURL) {
                    Label("Kanál", systemImage: "arrow.up.right")
                        .labelStyle(.titleAndIcon)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 44)
                }
                .accessibilityLabel("Otevřít Torenův kanál na YouTube")
            }

            Group {
                switch store.videos {
                case .loading:
                    VStack(alignment: .leading, spacing: 12) {
                        Bubble(stroke: Theme.tint) {
                            VStack(alignment: .leading, spacing: 8) {
                                SkeletonBlock(height: 18)
                                SkeletonBlock(height: 18, width: 180)
                            }
                        }
                        Theme.tint
                            .aspectRatio(16 / 9, contentMode: .fit)
                            .clipShape(PanelShape())
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Načítám Torenova videa")
                case .loaded(let videos):
                    if let latest = videos.first {
                        VideoSpeech(video: latest)
                    }
                case .failed(let message):
                    FeedErrorPanel(message: message) { Task { await store.loadVideos() } }
                }
            }
            .padding(16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.page)
        .clipShape(PanelShape())
        .overlay { PanelShape().strokeBorder(Theme.ink, lineWidth: Theme.line) }
    }
}

/// Toren mluví svým skutečným titulkem z RSS. Bublina ukazuje ocáskem na náhled.
private struct VideoSpeech: View {
    let video: Video

    var body: some View {
        Link(destination: video.url) {
            VStack(alignment: .leading, spacing: 8) {
                Bubble {
                    Text(video.title)
                        .font(Theme.letter(22, relativeTo: .title3))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Color.clear
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .overlay {
                        AsyncImage(url: video.thumbnail) { phase in
                            if let image = phase.image {
                                image.resizable().scaledToFill()
                            } else {
                                Theme.tint
                            }
                        }
                    }
                    .clipShape(PanelShape())
                    .overlay { PanelShape().strokeBorder(Theme.ink, lineWidth: Theme.line) }

                HStack(spacing: 6) {
                    Image(systemName: "play.rectangle.fill")
                        .foregroundStyle(Theme.ink)
                    Text("Toren · YouTube · \(Fmt.relative(video.published))")
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressScale())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Nejnovější video od Torena: \(video.title), \(Fmt.relative(video.published))")
        .accessibilityAddTraits(.isLink)
    }
}

/// RSS nedostupné: bez bubliny (nikdo nemluví), chyba u příčiny a cesta dál.
private struct FeedErrorPanel: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Torenova videa se nenačetla", systemImage: "exclamationmark.triangle.fill")
                .font(.headline)
                .foregroundStyle(Theme.alert)
            Text("\(message) Premiéry a tvoje tipy fungují dál, jsou uložené v telefonu.")
                .font(.subheadline)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button("Zkusit znovu") { Haptics.tap(); retry() }
                .secondaryGlass()
                .padding(.top, 4)
        }
    }
}

/// Stisk = jemné zmenšení (0,97), návrat pružinou.
struct PressScale: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(Theme.snappy, value: configuration.isPressed)
    }
}
