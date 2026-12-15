import Foundation

/// Svět (franšíza), který si fanoušek vybere v onboardingu.
struct World: Identifiable, Hashable {
    let id: String
    let name: String
}

/// Kolo tipovačky tržeb za první víkend v ČR.
struct TipRound: Hashable {
    let question: String
    /// Srovnání, které pomůže s odhadem. Vždy se zdrojem.
    let comparison: String
    let comparisonSource: String
    /// Výchozí hodnota posuvníku v mil. Kč (= srovnání, ne odhad komunity).
    let startMillions: Int
    /// Skutečné tržby podle UFD. Dokud nejsou zveřejněné: nil → v UI `[placeholder]`.
    let actualMillions: Int?
}

struct Film: Identifiable, Hashable {
    let id: String
    let title: String
    let worldID: String
    /// Den premiéry v ČR (půlnoc, Europe/Prague).
    let czRelease: Date
    let releaseSource: String
    /// Když datum není potvrzené distributorem, poznámka se ukáže v UI.
    let releaseNote: String?
    let tip: TipRound?
}

/// Seed data. Každý údaj má zdroj. Co zdroj nemá, je v UI `[placeholder]`.
enum SeedData {
    static let worlds: [World] = [
        World(id: "mcu", name: "MCU"),
        World(id: "dc", name: "DC"),
        World(id: "starwars", name: "Star Wars"),
        World(id: "duna", name: "Duna"),
        World(id: "lotr", name: "Pán prstenů"),
        World(id: "hp", name: "Harry Potter"),
    ]

    static let films: [Film] = [
        Film(
            id: "avengers-doomsday",
            title: "Avengers: Doomsday",
            worldID: "mcu",
            // Zdroj: Forbes.cz, „Noví Avengers ještě nejsou v kinech, ale už teď mají předprodeje za miliardu korun“
            // https://forbes.cz/novi-avengers-jeste-nejsou-v-kinech-ale-uz-ted-maji-predprodeje-za-miliardu-korun/
            // (datum 17. 12. 2026 uvedené v build briefu, AGENTS/studio/buildy/core-toren.md)
            czRelease: day(2026, 12, 17),
            releaseSource: "Forbes.cz",
            releaseNote: nil,
            tip: TipRound(
                question: "Kolik vydělá v Česku za první víkend?",
                // Zdroj: ČT24, 29. 4. 2019, „Masivní nástup komiksových Avengers v kinech lámal rekordy“
                // https://ct24.ceskatelevize.cz/ekonomika/2800994 – cca 58 mil. Kč a 344 tis. diváků (graf podle Kinomaniaku)
                comparison: "Endgame (2019) za první víkend: zhruba 58 mil. Kč",
                comparisonSource: "ČT24",
                startMillions: 58,
                actualMillions: nil // UFD zveřejní po víkendu → [placeholder]
            )
        ),
        Film(
            id: "duna-3",
            title: "Duna: Část třetí",
            worldID: "duna",
            // Zdroj: Deník.cz, 10. 7. 2026: „Premiéra filmu v českých kinech je zatím naplánována na 17. prosince 2026.“
            // https://www.denik.cz/kultura/duna-3-trailer/
            czRelease: day(2026, 12, 17),
            releaseSource: "Deník.cz",
            releaseNote: "datum v ČR zatím jen plánované",
            tip: nil
        ),
    ]

    /// Toren na YouTube. ID kanálu ze stránky https://www.youtube.com/@TorenCZ (externalId).
    static let channelID = "UC-juNdSdt1DOUo7fx2jA_9w"
    static let rssURL = URL(string: "https://www.youtube.com/feeds/videos.xml?channel_id=\(channelID)")!
    static let channelURL = URL(string: "https://www.youtube.com/@TorenCZ")!

    static let prague = TimeZone(identifier: "Europe/Prague")!

    static func day(_ y: Int, _ m: Int, _ d: Int, hour: Int = 0, minute: Int = 0) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = prague
        return cal.date(from: DateComponents(year: y, month: m, day: d, hour: hour, minute: minute))!
    }
}
