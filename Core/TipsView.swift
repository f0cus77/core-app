import SwiftUI

/// Tipovačka tržeb: otevřená kola, tvůj tip, tipy komunity (ukázka) a vyhodnocení po číslech UFD.
struct TipsView: View {
    @EnvironmentObject var store: Store
    @State private var path: [Route] = []
    @State private var tipping: Film?

    private var rounds: [Film] { SeedData.films.filter { $0.tip != nil } }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.gutter) {
                    Caption(fill: Theme.spot) {
                        Text("Tipni si tržby za první víkend v Česku. Po víkendu přijdou čísla UFD a uvidíš, kdo byl nejblíž.")
                            .font(Theme.letter(20, relativeTo: .title3))
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(rounds) { film in
                        if let round = film.tip {
                            RoundPanel(film: film, round: round) { tipping = film }
                            Leaderboard(film: film)
                            Evaluation(film: film, round: round)
                        }
                    }
                }
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 32)
            }
            .background(Theme.page)
            .navigationTitle("Tipy")
            .coreRoutes()
            .sheet(item: $tipping) { TipSheet(film: $0) }
        }
    }
}

private struct RoundPanel: View {
    @EnvironmentObject var store: Store
    let film: Film
    let round: TipRound
    let open: () -> Void

    var body: some View {
        let closed = film.czRelease <= store.now()
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(closed ? "Tipy uzavřené" : "Otevřené kolo").caps(16, color: Theme.muted)
                Spacer()
                if !closed {
                    Text("zavírá se za \(Fmt.remaining(film.czRelease.timeIntervalSince(store.now())))")
                        .font(.caption).foregroundStyle(Theme.muted)
                }
            }
            NavigationLink(value: Route.film(film.id)) {
                HStack {
                    Text(film.title.uppercased())
                        .font(Theme.display(34, relativeTo: .title))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(Theme.ink)
                }
            }
            .buttonStyle(PressScale())
            Text(round.question).font(.headline).foregroundStyle(Theme.ink)
            Text("\(round.comparison) · zdroj \(round.comparisonSource)")
                .font(.footnote).foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
            if let tip = store.tips[film.id] {
                HStack(alignment: .lastTextBaseline) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Tvůj tip").caps(15, color: Theme.muted)
                        Text(Fmt.millions(tip)).font(Theme.display(44, relativeTo: .title)).foregroundStyle(Theme.ink)
                    }
                    Spacer()
                    if !closed { Button("Změnit") { Haptics.tap(); open() }.secondaryGlass() }
                }
            } else if !closed {
                PrimaryButton(title: "Tipnout si", action: open).padding(.top, 4)
            }
        }
        .panel()
    }
}

/// Tipy komunity. Dokud není backend, jsou to ukázková čísla s viditelným štítkem.
private struct Leaderboard: View {
    @EnvironmentObject var store: Store
    let film: Film

    private struct Row: Identifiable { let id: String; let name: String; let millions: Int; let mine: Bool }

    var body: some View {
        var rows = SeedData.sampleTips.map { Row(id: $0.name, name: $0.name, millions: $0.millions, mine: false) }
        if let tip = store.tips[film.id] { rows.append(Row(id: "me", name: "Ty", millions: tip, mine: true)) }
        rows.sort { $0.millions > $1.millions }
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Tipy komunity").caps(17)
                SampleTag()
                Spacer()
                Text("pořadí až po číslech UFD").font(.caption).foregroundStyle(Theme.muted)
            }
            .padding(.bottom, 8)
            ForEach(rows) { row in
                HStack {
                    Text(row.name)
                        .font(row.mine ? .body.weight(.bold) : .body)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    Text(Fmt.millions(row.millions))
                        .font(Theme.display(22, relativeTo: .body))
                        .foregroundStyle(Theme.ink)
                }
                .padding(.horizontal, row.mine ? 8 : 0)
                .padding(.vertical, 8)
                .background(row.mine ? Theme.spot : Color.clear, in: Rectangle())
                .overlay(alignment: .bottom) { Rectangle().fill(Theme.ink.opacity(0.12)).frame(height: 1) }
            }
            if store.tips[film.id] == nil {
                Text("Ty: ještě nemáš tip.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
                    .padding(.top, 8)
            }
        }
        .panel()
    }
}

/// Vyhodnocení: jak bude vypadat po zveřejnění čísel UFD. Bez čísla žádný výsledek.
private struct Evaluation: View {
    @EnvironmentObject var store: Store
    let film: Film
    let round: TipRound

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Vyhodnocení").caps(17)
            row("Skutečnost podle UFD", round.actualMillions.map { Fmt.millions($0) } ?? "[placeholder]")
            row("Tvůj tip", store.tips[film.id].map { Fmt.millions($0) } ?? "—")
            row("Tvoje odchylka", diff ?? "[placeholder]")
            row("Tvoje pořadí", round.actualMillions == nil ? "[placeholder]" : "[po napojení komunity]")
            Text("UFD zveřejňuje tržby po víkendu. Do té doby se nic nevyhodnocuje.")
                .font(.caption)
                .foregroundStyle(Theme.muted)
        }
        .panel()
    }

    private var diff: String? {
        guard let actual = round.actualMillions, let tip = store.tips[film.id] else { return nil }
        let d = tip - actual
        return d == 0 ? "přesně" : "\(d > 0 ? "+" : "−")\(Fmt.millions(abs(d)))"
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.subheadline).foregroundStyle(Theme.muted)
            Spacer()
            Text(value).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.ink)
        }
    }
}
