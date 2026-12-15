import SwiftUI

// MARK: - Navigace

extension View {
    /// Cíle navigace sdílené všemi záložkami.
    func coreRoutes() -> some View {
        navigationDestination(for: Route.self) { route in
            switch route {
            case .film(let id):
                if let film = SeedData.film(id) { FilmDetailView(film: film) }
            case .theories(let id):
                if let film = SeedData.film(id) { TheoriesView(film: film) }
            }
        }
    }
}

// MARK: - Nadpis sekce: komiksový caption nad panelem

struct SectionTitle: View {
    let text: String
    var trailing: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(text).caps(17)
            Spacer()
            if let trailing {
                Text(trailing).font(.caption).foregroundStyle(Theme.muted)
            }
        }
        .padding(.top, 14)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Štítek „ukázka“ u komunitního obsahu. Musí být vidět, ne schovaný.
struct SampleTag: View {
    var text = "ukázka"

    var body: some View {
        Text(text)
            .font(.caption2.weight(.bold))
            .textCase(.uppercase)
            .foregroundStyle(Theme.muted)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .overlay { Rectangle().strokeBorder(Theme.muted, style: StrokeStyle(lineWidth: 1, dash: [3, 2])) }
            .accessibilityLabel("Ukázkový obsah")
    }
}

/// Razítko výsledku (PRAVDA / OMYL). Rovné, inkoustové, bez rotace.
struct Stamp: View {
    let text: String
    var filled = false

    var body: some View {
        Text(text)
            .font(Theme.display(22, relativeTo: .headline))
            .tracking(1)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 2)
            .background(filled ? Theme.spot : Theme.page)
            .overlay { Rectangle().strokeBorder(Theme.ink, lineWidth: 2) }
    }
}

/// Volba jako malý panel. Vybraná = přímá barva. Používá hodnocení, hlasování o teoriích a výběr světů.
struct ChoicePanel: View {
    let title: String
    var subtitle: String? = nil
    let selected: Bool
    var enabled = true
    var minHeight: CGFloat = 48
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Theme.letter(19, relativeTo: .headline))
                    .foregroundStyle(Theme.ink)
                if let subtitle {
                    Text(subtitle).font(.caption).foregroundStyle(selected ? Theme.ink : Theme.muted)
                }
            }
            .lineLimit(2)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: minHeight, alignment: .leading)
            .background(selected ? Theme.spot : Theme.page, in: PanelShape())
            .overlay { PanelShape().strokeBorder(Theme.ink, lineWidth: Theme.line) }
            .contentShape(PanelShape())
        }
        .buttonStyle(PressScale())
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.45)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Plné tlačítko hlavní akce (nativní Liquid Glass v přímé barvě).
struct PrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            Text(title)
                .font(.headline)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, minHeight: 34)
        }
        .primaryGlass()
        .controlSize(.large)
    }
}

// MARK: - Výběr světů (onboarding i sheet)

struct WorldGrid: View {
    @EnvironmentObject var store: Store

    private let columns = [GridItem(.flexible(), spacing: Theme.gutter), GridItem(.flexible(), spacing: Theme.gutter)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: Theme.gutter) {
            ForEach(SeedData.worlds) { world in
                let on = store.worldIDs.contains(world.id)
                let count = SeedData.films.filter { $0.worldID == world.id }.count
                ChoicePanel(title: world.name,
                            subtitle: count == 0 ? "zatím bez ohlášené premiéry" : (count == 1 ? "1 ohlášená premiéra" : "\(count) ohlášené premiéry"),
                            selected: on, minHeight: 72) {
                    store.setWorld(world.id, on: !on)
                }
            }
        }
    }
}

// MARK: - Torenovo video jako řádek („Co vidět předtím“)

struct VideoRow: View {
    let video: Video

    var body: some View {
        Link(destination: video.url) {
            HStack(alignment: .top, spacing: 12) {
                Color.clear
                    .frame(width: 128)
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .overlay {
                        AsyncImage(url: video.thumbnail) { phase in
                            if let image = phase.image { image.resizable().scaledToFill() } else { Theme.tint }
                        }
                    }
                    .clipShape(PanelShape())
                    .overlay { PanelShape().strokeBorder(Theme.ink, lineWidth: 1) }
                VStack(alignment: .leading, spacing: 4) {
                    Text(video.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                    Text(Fmt.relative(video.published))
                        .font(.caption)
                        .foregroundStyle(Theme.muted)
                }
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressScale())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Video od Torena: \(video.title)")
        .accessibilityAddTraits(.isLink)
    }
}

/// Seznam Torenových videí k filmu se stavy načítání a chyby.
struct FilmVideos: View {
    @EnvironmentObject var store: Store
    let film: Film

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            switch store.videos {
            case .loading:
                ForEach(0..<2, id: \.self) { _ in
                    HStack(spacing: 12) {
                        SkeletonBlock(height: 72, width: 128)
                        VStack(alignment: .leading, spacing: 6) {
                            SkeletonBlock(height: 14)
                            SkeletonBlock(height: 14, width: 120)
                        }
                    }
                }
                .accessibilityLabel("Načítám Torenova videa")
            case .failed:
                Text("Torenova videa se teď nenačetla. Zkus to znovu stažením stránky dolů.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.alert)
            case .loaded:
                let list = store.videos(for: film)
                if list.isEmpty {
                    Text("V posledních 15 videích Toren o filmu nemluvil.")
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted)
                } else {
                    ForEach(list.prefix(3)) { VideoRow(video: $0) }
                }
            }
        }
        .panel()
    }
}
