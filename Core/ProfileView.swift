import SwiftUI

/// Profil: odznaky, historie tipů, světy, zdroje dat.
struct ProfileView: View {
    @EnvironmentObject var store: Store
    @State private var path: [Route] = []
    @State private var pickingWorlds = false
    @State private var confirmReset = false

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.gutter) {
                    summary

                    SectionTitle(text: "Odznaky", trailing: "\(store.badges.filter(\.earned).count) z \(store.badges.count)")
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.gutter), GridItem(.flexible(), spacing: Theme.gutter)],
                              spacing: Theme.gutter) {
                        ForEach(store.badges) { BadgeTile(badge: $0) }
                    }

                    SectionTitle(text: "Historie tipů")
                    history

                    SectionTitle(text: "Tvoje světy")
                    Button { Haptics.tap(); pickingWorlds = true } label: {
                        HStack {
                            Text(worldNames).font(.headline).foregroundStyle(Theme.ink).multilineTextAlignment(.leading)
                            Spacer()
                            Text("Změnit").font(.subheadline.weight(.semibold)).foregroundStyle(Theme.ink)
                        }
                        .panel(padding: 14)
                    }
                    .buttonStyle(PressScale())

                    SectionTitle(text: "Odkud jsou data")
                    sources

                    Button("Začít znovu (onboarding)") { confirmReset = true }
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                        .frame(minHeight: 44)
                }
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 32)
            }
            .background(Theme.page)
            .navigationTitle("Profil")
            .coreRoutes()
            .sheet(isPresented: $pickingWorlds) { WorldsSheet() }
            .confirmationDialog("Smazat tipy, hlasy a světy v tomhle telefonu?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Začít znovu", role: .destructive) { store.reset() }
                Button("Zrušit", role: .cancel) {}
            }
        }
    }

    private var worldNames: String {
        let names = SeedData.worlds.filter { store.worldIDs.contains($0.id) }.map(\.name)
        return names.isEmpty ? "Zatím žádný svět" : names.joined(separator: " · ")
    }

    private var summary: some View {
        let earned = store.badges.filter(\.earned).count
        return Caption(fill: earned > 0 ? Theme.spot : Theme.page) {
            Text(earned == 0
                 ? "Zatím žádný odznak. První získáš tipem na tržby."
                 : "Tipů: \(store.state.tips.count) · viděl jsi: \(store.state.seen.count) · trefené teorie: \(store.correctCalls.count)")
                .font(Theme.letter(21, relativeTo: .title3))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder private var history: some View {
        let tips = store.state.tips.sorted { $0.key < $1.key }.map { TipItem(id: $0.key, millions: $0.value) }
        if tips.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Žádný tip zatím.").font(.headline).foregroundStyle(Theme.ink)
                Text("Tipovačka k nejbližší premiéře je na obrazovce Dnes.")
                    .font(.subheadline).foregroundStyle(Theme.muted)
            }
            .panel()
        } else {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(tips) { item in
                    if let film = SeedData.film(item.id) {
                        NavigationLink(value: Route.film(item.id)) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(film.title).font(.headline).foregroundStyle(Theme.ink)
                                    Text(status(film)).font(.caption).foregroundStyle(Theme.muted)
                                }
                                Spacer()
                                Text(Fmt.millions(item.millions)).font(Theme.display(24, relativeTo: .body)).foregroundStyle(Theme.ink)
                            }
                            .padding(.vertical, 8)
                        }
                        .buttonStyle(PressScale())
                    }
                }
            }
            .panel()
        }
    }

    private func status(_ film: Film) -> String {
        let when = store.state.tipDates[film.id].map { "tip \(Fmt.dayMonth($0))" } ?? "tip"
        if let actual = film.tip?.actualMillions { return "\(when) · skutečnost \(Fmt.millions(actual))" }
        return "\(when) · čeká na čísla UFD"
    }

    private var sources: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(SeedData.sources.indices, id: \.self) { i in
                let item = SeedData.sources[i]
                if let url = URL(string: item.url) {
                    Link(destination: url) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(item.what).font(.subheadline).foregroundStyle(Theme.ink).multilineTextAlignment(.leading)
                            Spacer()
                            Text(item.source).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.ink)
                            Image(systemName: "arrow.up.right").font(.caption).foregroundStyle(Theme.ink)
                        }
                    }
                }
            }
            Text("Komunitní příspěvky, tipy ostatních a komunitní teorie jsou ukázka. Torenovy teorie jsou `[Torenova teorie]`, dokud je nezadá sám.")
                .font(.caption)
                .foregroundStyle(Theme.muted)
        }
        .panel()
    }
}

private struct TipItem: Identifiable {
    let id: String
    let millions: Int
}

private struct BadgeTile: View {
    let badge: Store.Badge

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: badge.symbol)
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.ink)
                .frame(width: 40, height: 40)
                .background(badge.earned ? Theme.spot : Theme.page, in: Circle())
                .overlay { Circle().strokeBorder(badge.earned ? Theme.ink : Theme.muted, style: StrokeStyle(lineWidth: Theme.line, dash: badge.earned ? [] : [4, 3])) }
            Text(badge.name).font(Theme.display(22, relativeTo: .headline)).foregroundStyle(badge.earned ? Theme.ink : Theme.muted)
            Text(badge.how).font(.caption).foregroundStyle(Theme.muted).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
        .panel(padding: 12)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(badge.name), \(badge.earned ? "získáno" : "zatím ne"). \(badge.how)")
    }
}
