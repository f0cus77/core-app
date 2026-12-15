import SwiftUI

/// Obrazovka Dnes (hero). Hierarchie: 1. odpočet do nejbližší premiéry, 2. otevřená tipovačka, 3. nejnovější video od Torena.
struct TodayView: View {
    @EnvironmentObject var store: Store
    @State private var tipping: Film?
    @State private var pickingWorlds = false

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    content
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                }
                .scrollIndicators(.hidden)
                .background(Theme.ground)
                .refreshable { await store.loadVideos() }
                .task {
                    await store.loadVideos()
                    if store.demoScreen == "scrolled" {
                        try? await Task.sleep(for: .milliseconds(300))
                        proxy.scrollTo("video", anchor: .top)
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { Haptics.tap(); pickingWorlds = true } label: {
                        Label(worldsLabel, systemImage: "circle.grid.2x2")
                            .labelStyle(.titleAndIcon)
                            .font(.subheadline.weight(.semibold))
                    }
                    .accessibilityLabel("Tvoje světy: \(worldsLabel)")
                }
            }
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
        VStack(alignment: .leading, spacing: 0) {
            Text(Fmt.longDay(now))
                .caps()
                .padding(.top, 4)
                .arrive(0)

            if let film = store.nextPremiere(at: now) {
                PremiereHero(film: film, sameDay: store.sameDay(as: film))
                    .arrive(1)
                if let round = film.tip, film.czRelease > now {
                    TipBlock(film: film, round: round, myTip: store.tips[film.id]) { tipping = film }
                        .padding(.top, 30)
                        .arrive(2)
                }
            } else {
                EmptyPremiere(fallback: store.nextPremiere(at: now, in: SeedData.films)) { pickingWorlds = true }
                    .arrive(1)
            }

            VideoSection()
                .id("video")
                .padding(.top, 40)
                .arrive(3)
        }
    }
}

// MARK: - 1. Nejbližší premiéra

private struct PremiereHero: View {
    @EnvironmentObject var store: Store
    let film: Film
    let sameDay: [Film]

    private var worldName: String { SeedData.worlds.first { $0.id == film.worldID }?.name ?? "" }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Nejbližší premiéra · \(worldName)")
                .caps(Theme.accentInk)
                .padding(.top, 22)

            Text(film.title.uppercased())
                .font(Theme.display(54, relativeTo: .largeTitle))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
                .accessibilityAddTraits(.isHeader)

            TimelineView(.periodic(from: .now, by: 1)) { ctx in
                Countdown(release: film.czRelease, now: store.now(ctx.date))
            }
            .padding(.top, 10)

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
                .padding(.top, 2)

            PremiereRail(film: film, now: store.now(Date()))
                .padding(.top, 24)

            ForEach(sameDay) { other in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("Ve stejný den")
                        .caps()
                    VStack(alignment: .leading, spacing: 2) {
                        Text(other.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                        Text([other.releaseNote, "zdroj \(other.releaseSource)"].compactMap { $0 }.joined(separator: " · "))
                            .font(.caption)
                            .foregroundStyle(Theme.muted)
                    }
                }
                .padding(.top, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .top) { Rectangle().fill(Theme.line).frame(height: 1).offset(y: 0) }
                .padding(.top, 20)
            }
        }
    }

    private var subtitle: String {
        "do premiéry v českých kinech · \(Fmt.shortDay(film.czRelease)) · zdroj \(film.releaseSource)"
    }
}

// MARK: - Prázdný stav: ve zvolených světech nic nepremiéruje

private struct EmptyPremiere: View {
    @EnvironmentObject var store: Store
    let fallback: Film?
    let addWorlds: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Tvoje světy: \(SeedData.worlds.filter { store.worldIDs.contains($0.id) }.map(\.name).joined(separator: ", "))")
                .caps(Theme.accentInk)
                .padding(.top, 22)

            Text("Ve tvých světech teď nic nepremiéruje")
                .font(Theme.display(52, relativeTo: .largeTitle))
                .textCase(.uppercase)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)

            Text("Až ohlásí datum v českých kinech, objeví se tady odpočet a tipovačka.")
                .font(.body)
                .foregroundStyle(Theme.muted)
                .padding(.top, 10)

            Button(action: { Haptics.tap(); addWorlds() }) {
                Text("Přidat světy")
                    .font(.headline)
                    .foregroundStyle(Theme.onAccent)
                    .frame(maxWidth: .infinity, minHeight: 34)
            }
            .primaryGlass()
            .controlSize(.large)
            .padding(.top, 22)

            if let fallback {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Mezitím v kinech").caps()
                    Text("\(fallback.title) · \(Fmt.shortDay(fallback.czRelease))")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                }
                .padding(.top, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .top) { Rectangle().fill(Theme.line).frame(height: 1) }
                .padding(.top, 26)
            }
        }
    }
}

// MARK: - 2. Otevřená tipovačka

private struct TipBlock: View {
    @EnvironmentObject var store: Store
    let film: Film
    let round: TipRound
    let myTip: Int?
    let open: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("Tipovačka · otevřená").caps(Theme.accentInk)
                Spacer(minLength: 8)
                TimelineView(.periodic(from: .now, by: 30)) { ctx in
                    Text("zavírá se za \(Fmt.remaining(film.czRelease.timeIntervalSince(store.now(ctx.date))))")
                        .font(.caption)
                        .foregroundStyle(Theme.muted)
                        .monospacedDigit()
                }
            }

            Text(round.question)
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)

            Text("\(round.comparison) · zdroj \(round.comparisonSource)")
                .font(.footnote)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)

            if let myTip {
                HStack(alignment: .lastTextBaseline) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Tvůj tip").caps()
                        Text(Fmt.millions(myTip))
                            .font(Theme.display(44, relativeTo: .title))
                            .foregroundStyle(Theme.ink)
                    }
                    Spacer()
                    Button("Změnit") { Haptics.tap(); open() }
                        .secondaryGlass()
                        .tint(Theme.ink)
                }
                .padding(.top, 16)

                Text("Skutečnost: [placeholder] · UFD zveřejní po víkendu")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
                    .padding(.top, 8)
            } else {
                Button(action: { Haptics.tap(); open() }) {
                    Text("Tipnout si")
                        .font(.headline)
                        .foregroundStyle(Theme.onAccent)
                        .frame(maxWidth: .infinity, minHeight: 34)
                }
                .primaryGlass()
                .controlSize(.large)
                .padding(.top, 18)
            }
        }
        .paper()
    }
}

// MARK: - 3. Nejnovější video od Torena (živé RSS)

private struct VideoSection: View {
    @EnvironmentObject var store: Store

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Od Torena").caps()
                Spacer()
                Link(destination: SeedData.channelURL) {
                    Label("Kanál", systemImage: "arrow.up.right")
                        .labelStyle(.titleAndIcon)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                }
                .accessibilityLabel("Otevřít Torenův kanál na YouTube")
            }

            switch store.videos {
            case .loading:
                VStack(alignment: .leading, spacing: 10) {
                    Theme.surface2
                        .aspectRatio(16 / 9, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusBlock, style: .continuous))
                    SkeletonBlock(height: 18)
                    SkeletonBlock(height: 18, width: 200)
                    SkeletonBlock(height: 12, width: 110)
                }
                .accessibilityLabel("Načítám Torenova videa")
            case .loaded(let videos):
                if let latest = videos.first {
                    VideoCard(video: latest)
                }
            case .failed(let message):
                FeedErrorView(message: message) { Task { await store.loadVideos() } }
            }
        }
    }
}

private struct VideoCard: View {
    let video: Video

    var body: some View {
        Link(destination: video.url) {
            VStack(alignment: .leading, spacing: 10) {
                Color.clear
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .overlay {
                        AsyncImage(url: video.thumbnail) { phase in
                            if let image = phase.image {
                                image.resizable().scaledToFill()
                            } else {
                                Theme.surface2
                            }
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: Theme.radiusBlock, style: .continuous))
                    .overlay(alignment: .bottomLeading) {
                        Label("YouTube", systemImage: "play.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 9).padding(.vertical, 5)
                            .background(.black.opacity(0.72), in: RoundedRectangle(cornerRadius: Theme.radiusTag, style: .continuous))
                            .padding(10)
                    }

                Text(video.title)
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)

                Text("Nejnovější video · \(Fmt.relative(video.published))")
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressScale())
        .accessibilityLabel("Nejnovější video od Torena: \(video.title), \(Fmt.relative(video.published))")
    }
}

private struct FeedErrorView: View {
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
                .tint(Theme.ink)
                .padding(.top, 6)
        }
        .paper()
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
