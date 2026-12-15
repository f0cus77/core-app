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
    /// „Kino ČR“ nebo streamovací služba.
    let venue: String
    let releaseSource: String
    let releaseSourceURL: String
    /// Když datum není potvrzené distributorem, poznámka se ukáže v UI.
    let releaseNote: String?
    let tip: TipRound?
    /// Slova, podle kterých se v Torenově RSS najdou videa k filmu („Co vidět předtím“).
    let keywords: [String]
}

/// Teorie k filmu. Torenovy jsou jen `[Torenova teorie]` s odkazem na jeho skutečné video, komunitní jsou ukázka.
struct Theory: Identifiable, Hashable {
    let id: String
    let filmID: String
    /// nil = ukázka komunity
    let torenVideo: (title: String, id: String)?
    let text: String

    var isToren: Bool { torenVideo != nil }

    static func == (a: Theory, b: Theory) -> Bool { a.id == b.id }
    func hash(into h: inout Hasher) { h.combine(id) }
}

/// Příspěvek v diskuzi. `sample` = ukázkový obsah komunity, `mine` = napsal uživatel v telefonu.
struct Post: Identifiable, Hashable, Codable {
    let id: String
    let filmID: String
    let author: String
    let text: String
    let spoiler: Bool
    let sample: Bool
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

    static func world(_ id: String) -> World? { worlds.first { $0.id == id } }

    static let films: [Film] = [
        Film(
            id: "avengers-doomsday",
            title: "Avengers: Doomsday",
            worldID: "mcu",
            // Zdroj: Forbes.cz, „Noví Avengers ještě nejsou v kinech, ale už teď mají předprodeje za miliardu korun“
            // (datum 17. 12. 2026 uvedené v build briefu, AGENTS/studio/buildy/core-toren.md)
            czRelease: day(2026, 12, 17),
            venue: "Kino ČR",
            releaseSource: "Forbes.cz",
            releaseSourceURL: "https://forbes.cz/novi-avengers-jeste-nejsou-v-kinech-ale-uz-ted-maji-predprodeje-za-miliardu-korun/",
            releaseNote: nil,
            tip: TipRound(
                question: "Kolik vydělá v Česku za první víkend?",
                // Zdroj: ČT24, 29. 4. 2019, „Masivní nástup komiksových Avengers v kinech lámal rekordy“
                // https://ct24.ceskatelevize.cz/ekonomika/2800994 – cca 58 mil. Kč a 344 tis. diváků (graf podle Kinomaniaku)
                comparison: "Endgame (2019) za první víkend: zhruba 58 mil. Kč",
                comparisonSource: "ČT24",
                startMillions: 58,
                actualMillions: nil // UFD zveřejní po víkendu → [placeholder]
            ),
            keywords: ["doomsday", "avengers"]
        ),
        Film(
            id: "duna-3",
            title: "Duna: Část třetí",
            worldID: "duna",
            // Zdroj: Deník.cz, 10. 7. 2026: „Premiéra filmu v českých kinech je zatím naplánována na 17. prosince 2026.“
            czRelease: day(2026, 12, 17),
            venue: "Kino ČR",
            releaseSource: "Deník.cz",
            releaseSourceURL: "https://www.denik.cz/kultura/duna-3-trailer/",
            releaseNote: "datum v ČR zatím jen plánované",
            tip: nil,
            keywords: ["duna", "dune", "dunahajp"]
        ),
        Film(
            id: "hp-serial",
            title: "Harry Potter a Kámen mudrců (seriál)",
            worldID: "hp",
            // Zdroj: Kinobox, premiéra v ČR 25. 12. 2026; nápověda HBO Max: „začíná na HBO Max o Vánocích 2026“
            czRelease: day(2026, 12, 25),
            venue: "HBO Max",
            releaseSource: "Kinobox",
            releaseSourceURL: "https://www.kinobox.cz/film/2683200",
            releaseNote: "HBO Max uvádí „o Vánocích 2026“",
            tip: nil,
            keywords: ["potter"]
        ),
        Film(
            id: "starfighter",
            title: "Star Wars: Starfighter",
            worldID: "starwars",
            // Zdroj: Kinobox, premiéra v ČR 27. 5. 2027 (shodně cc.cz)
            czRelease: day(2027, 5, 27),
            venue: "Kino ČR",
            releaseSource: "Kinobox",
            releaseSourceURL: "https://www.kinobox.cz/film/3412519",
            releaseNote: nil,
            tip: nil,
            keywords: ["starfighter", "star wars"]
        ),
    ]

    static func film(_ id: String) -> Film? { films.first { $0.id == id } }

    /// Teorie. Torenovy: jen odkaz na jeho skutečné video z RSS + `[Torenova teorie]`. Žádné citace.
    static let theories: [Theory] = [
        Theory(id: "t-doom-toren-1", filmID: "avengers-doomsday",
               torenVideo: ("ROZBOR finálního traileru AVENGERS: DOOMSDAY!", "ohveCdTs51A"), // RSS, 26. 11. 2026
               text: "[Torenova teorie]"),
        Theory(id: "t-doom-toren-2", filmID: "avengers-doomsday",
               torenVideo: ("Rozpitvání DOOMSDAY traileru a Toren-Merch!", "KXcJox7cZSU"), // RSS, 27. 11. 2026
               text: "[Torenova teorie]"),
        Theory(id: "t-doom-sample-1", filmID: "avengers-doomsday", torenVideo: nil,
               text: "Doom nebude hlavní padouch, jen loutka někoho dalšího."),
        Theory(id: "t-doom-sample-2", filmID: "avengers-doomsday", torenVideo: nil,
               text: "Ve scéně po titulcích se objeví postavy z jiného vesmíru."),
        Theory(id: "t-duna-sample-1", filmID: "duna-3", torenVideo: nil,
               text: "Film skončí jinak než kniha Spasitel Duny."),
    ]

    /// Ukázkový obsah komunity (v UI vždy se štítkem „ukázka“).
    static let samplePosts: [Post] = [
        Post(id: "p1", filmID: "avengers-doomsday", author: "Divák A", text: "Lístky na čtvrtek mám. Kdo jde taky na první projekci?", spoiler: false, sample: true),
        Post(id: "p2", filmID: "avengers-doomsday", author: "Divák B", text: "Dá se jít bez Endgame, nebo si to mám pustit znovu?", spoiler: false, sample: true),
        Post(id: "p3", filmID: "avengers-doomsday", author: "Divák C", text: "Scénu po titulcích jsem vůbec nečekal. Kdo to tipnul?", spoiler: true, sample: true),
        Post(id: "p4", filmID: "avengers-doomsday", author: "Divák D", text: "Ten konec mění, co čekat od dalšího filmu.", spoiler: true, sample: true),
        Post(id: "p5", filmID: "duna-3", author: "Divák E", text: "IMAX, nebo klasika? Kam jdete?", spoiler: false, sample: true),
    ]

    /// Ukázkové tipy komunity pro žebříček (mil. Kč). Nejsou to skutečné tipy.
    static let sampleTips: [(name: String, millions: Int)] = [
        ("Divák A", 52), ("Divák B", 61), ("Divák C", 70), ("Divák D", 45), ("Divák E", 80),
    ]

    /// Hodnocení na 3 ťuknutí: tři otázky, každá tři odpovědi.
    static let ratingQuestions: [(question: String, answers: [String])] = [
        ("Celkově", ["Slabé", "Dobré", "Pecka"]),
        ("Splnilo hype?", ["Ne", "Napůl", "Ano"]),
        ("Znovu do kina?", ["Ne", "Možná", "Ano"]),
    ]

    /// Toren na YouTube. ID kanálu ze stránky https://www.youtube.com/@TorenCZ (externalId).
    static let channelID = "UC-juNdSdt1DOUo7fx2jA_9w"
    static let rssURL = URL(string: "https://www.youtube.com/feeds/videos.xml?channel_id=\(channelID)")!
    static let channelURL = URL(string: "https://www.youtube.com/@TorenCZ")!

    /// Zdroje pro obrazovku Profil.
    static let sources: [(what: String, source: String, url: String)] = [
        ("Avengers: Doomsday, premiéra ČR", "Forbes.cz", "https://forbes.cz/novi-avengers-jeste-nejsou-v-kinech-ale-uz-ted-maji-predprodeje-za-miliardu-korun/"),
        ("Duna: Část třetí, premiéra ČR", "Deník.cz", "https://www.denik.cz/kultura/duna-3-trailer/"),
        ("Harry Potter (seriál), premiéra", "Kinobox", "https://www.kinobox.cz/film/2683200"),
        ("Star Wars: Starfighter, premiéra ČR", "Kinobox", "https://www.kinobox.cz/film/3412519"),
        ("Endgame, první víkend ČR", "ČT24", "https://ct24.ceskatelevize.cz/ekonomika/2800994"),
        ("Torenova videa", "YouTube RSS", "https://www.youtube.com/feeds/videos.xml?channel_id=UC-juNdSdt1DOUo7fx2jA_9w"),
    ]

    static let prague = TimeZone(identifier: "Europe/Prague")!

    static func day(_ y: Int, _ m: Int, _ d: Int, hour: Int = 0, minute: Int = 0) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = prague
        return cal.date(from: DateComponents(year: y, month: m, day: d, hour: hour, minute: minute))!
    }
}
