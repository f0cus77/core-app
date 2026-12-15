import SwiftUI

/// Kalendář premiér podle zvolených světů (kina ČR + streaming). Jen ohlášená data se zdrojem.
struct CalendarView: View {
    @EnvironmentObject var store: Store
    @State private var path: [Route] = []
    @State private var all = false
    @State private var pickingWorlds = false

    private var films: [Film] {
        let now = store.now()
        return (all ? SeedData.films : store.myFilms)
            .filter { $0.czRelease.addingTimeInterval(4 * 86_400) > now }
            .sorted { $0.czRelease < $1.czRelease }
    }

    private struct MonthGroup: Identifiable {
        let id: String
        var films: [Film]
    }

    /// Měsíce v pořadí, ve kterém přijdou.
    private var months: [MonthGroup] {
        var out: [MonthGroup] = []
        for film in films {
            let key = Fmt.month(film.czRelease)
            if let i = out.firstIndex(where: { $0.id == key }) { out[i].films.append(film) } else { out.append(MonthGroup(id: key, films: [film])) }
        }
        return out
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.gutter) {
                    Picker("Rozsah", selection: $all) {
                        Text("Moje světy").tag(false)
                        Text("Všechny").tag(true)
                    }
                    .pickerStyle(.segmented)

                    if months.isEmpty {
                        empty
                    }
                    ForEach(months) { month in
                        SectionTitle(text: month.id)
                        ForEach(month.films) { film in
                            NavigationLink(value: Route.film(film.id)) { CalendarRow(film: film) }
                                .buttonStyle(PressScale())
                        }
                    }

                    Text("Jen premiéry s ohlášeným datem v ČR. Další světy přibudou, až distributor datum potvrdí.")
                        .font(.caption)
                        .foregroundStyle(Theme.muted)
                        .padding(.top, 8)
                }
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 32)
            }
            .background(Theme.page)
            .navigationTitle("Kalendář")
            .coreRoutes()
            .sheet(isPresented: $pickingWorlds) { WorldsSheet() }
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Ve tvých světech zatím nic ohlášeného.")
                .font(Theme.letter(24, relativeTo: .title3))
                .foregroundStyle(Theme.ink)
            Text("Vybrané: \(SeedData.worlds.filter { store.worldIDs.contains($0.id) }.map(\.name).joined(separator: ", ")). Přidej svět, nebo se podívej na všechny premiéry.")
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
            PrimaryButton(title: "Přidat světy") { pickingWorlds = true }
            Button("Ukázat všechny premiéry") { withAnimation(Theme.snappy) { all = true } }
                .secondaryGlass()
        }
        .panel()
    }
}

private struct CalendarRow: View {
    @EnvironmentObject var store: Store
    let film: Film

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(spacing: 0) {
                Text(Fmt.dayNumber(film.czRelease))
                    .font(Theme.display(40, relativeTo: .title))
                Text(Fmt.weekday(film.czRelease))
                    .caps(15)
            }
            .foregroundStyle(Theme.ink)
            .frame(width: 72)
            .frame(maxHeight: .infinity)
            .background(store.tips[film.id] != nil || store.hasSeen(film) ? Theme.spot : Theme.page)
            .overlay(alignment: .trailing) { Rectangle().fill(Theme.ink).frame(width: Theme.line) }

            VStack(alignment: .leading, spacing: 4) {
                Text(film.title)
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Text("\(SeedData.world(film.worldID)?.name ?? "") · \(film.venue)")
                    .font(.subheadline)
                    .foregroundStyle(Theme.ink)
                Text([film.releaseNote, "zdroj \(film.releaseSource)"].compactMap { $0 }.joined(separator: " · "))
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.leading)
            }
            .padding(12)
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.ink)
                .padding(12)
                .frame(maxHeight: .infinity)
        }
        .fixedSize(horizontal: false, vertical: true)
        .background(Theme.page)
        .clipShape(PanelShape())
        .overlay { PanelShape().strokeBorder(Theme.ink, lineWidth: Theme.line) }
        .accessibilityElement(children: .combine)
    }
}
