import SwiftUI

/// Co si appka pamatuje v telefonu. Supabase až po schválení.
struct UserState: Codable, Equatable {
    var onboarded = false
    var worldIDs: Set<String> = ["mcu", "duna"]
    /// id filmu → tip v mil. Kč
    var tips: [String: Int] = [:]
    var tipDates: [String: Date] = [:]
    /// filmy, u kterých uživatel ťukl „Viděl jsem“
    var seen: Set<String> = []
    /// id filmu → index odpovědi na každou ze 3 otázek (-1 = zatím ne)
    var ratings: [String: [Int]] = [:]
    /// id teorie → true = věřím, false = nevěřím
    var votes: [String: Bool] = [:]
    /// id teorie → true = pravda, false = omyl (uzavírá Toren ve Studiu; v demu ukázka)
    var resolutions: [String: Bool] = [:]
    /// vlastní příspěvky do diskuze
    var posts: [Post] = []
}

enum Route: Hashable {
    case film(String)
    case theories(String)
}

/// Stav appky. Lokální seed data + živé RSS.
@MainActor
final class Store: ObservableObject {
    enum VideoState: Equatable {
        case loading
        case loaded([Video])
        case failed(String)
    }

    // MARK: Demo režim pro screenshoty ze simulátoru: `-demo -screen <název>`
    let demo = ProcessInfo.processInfo.arguments.contains("-demo")
    let demoScreen: String? = {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-screen"), i + 1 < args.count else { return nil }
        return args[i + 1]
    }()

    @Published var videos: VideoState = .loading
    @Published var state: UserState {
        didSet { if !demo, state != oldValue { save() } }
    }

    private static let key = "core.state.v1"

    init() {
        let isDemo = ProcessInfo.processInfo.arguments.contains("-demo")
        if isDemo {
            let args = ProcessInfo.processInfo.arguments
            let screen = args.firstIndex(of: "-screen").flatMap { $0 + 1 < args.count ? args[$0 + 1] : nil }
            state = Self.demoState(for: screen)
        } else if let data = UserDefaults.standard.data(forKey: Self.key),
                  let saved = try? JSONDecoder().decode(UserState.self, from: data) {
            state = saved
        } else {
            state = UserState()
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(state) { UserDefaults.standard.set(data, forKey: Self.key) }
    }

    /// Výchozí stav pro každý screenshot. Demo nikdy nesahá na uložená data.
    private static func demoState(for screen: String?) -> UserState {
        var s = UserState()
        s.onboarded = screen != "onboarding"
        let doom = "avengers-doomsday"
        if ["empty", "calendar-empty"].contains(screen ?? "") { s.worldIDs = ["lotr"] }
        if ["tipped", "tips", "profile", "detail-seen", "detail-spoilers", "theories", "theories-closed"].contains(screen ?? "") {
            s.tips[doom] = 64
            s.tipDates[doom] = SeedData.day(2026, 12, 14, hour: 20)
        }
        if ["detail-seen", "detail-spoilers", "theories", "theories-closed", "profile"].contains(screen ?? "") {
            s.seen = [doom]
            s.ratings[doom] = [2, 1, -1]
            s.votes = ["t-doom-sample-1": true, "t-doom-sample-2": false]
        }
        if ["theories-closed", "profile"].contains(screen ?? "") {
            // Ukázka: Toren uzavřel komunitní teorii jako pravdu – uživatel jí věřil → odznak Věštec.
            s.resolutions = ["t-doom-sample-1": true]
            s.ratings[doom] = [2, 1, 2]
        }
        return s
    }

    /// V demu pevně 15. 12. 2026 17:41 (Praha), aby odpočet na screenshotech seděl.
    func now(_ real: Date = Date()) -> Date {
        demo ? SeedData.day(2026, 12, 15, hour: 17, minute: 41) : real
    }

    // MARK: Premiéry
    var worldIDs: Set<String> { state.worldIDs }
    var myFilms: [Film] { SeedData.films.filter { state.worldIDs.contains($0.worldID) } }

    /// Nejbližší premiéra, která ještě neskončila (premiéra + 4 dny prvního víkendu).
    func nextPremiere(at now: Date, in films: [Film]? = nil) -> Film? {
        (films ?? myFilms)
            .filter { $0.czRelease.addingTimeInterval(4 * 86_400) > now }
            .sorted { a, b in
                // stejný den: dřív film s otevřenou tipovačkou
                if a.czRelease != b.czRelease { return a.czRelease < b.czRelease }
                return a.tip != nil && b.tip == nil
            }
            .first
    }

    func sameDay(as film: Film) -> [Film] {
        myFilms.filter { $0.id != film.id && Calendar.current.isDate($0.czRelease, inSameDayAs: film.czRelease) }
    }

    func setWorld(_ id: String, on: Bool) {
        if on { state.worldIDs.insert(id) } else { state.worldIDs.remove(id) }
    }

    func finishOnboarding() { state.onboarded = true }

    // MARK: Tipy
    var tips: [String: Int] { state.tips }

    func saveTip(_ millions: Int, for film: Film) {
        state.tips[film.id] = millions
        state.tipDates[film.id] = now()
    }

    // MARK: Viděl jsem, hodnocení, diskuze
    func hasSeen(_ film: Film) -> Bool { state.seen.contains(film.id) }
    func markSeen(_ film: Film) { state.seen.insert(film.id) }

    func rating(_ film: Film) -> [Int] { state.ratings[film.id] ?? [-1, -1, -1] }
    func rate(_ film: Film, question: Int, answer: Int) {
        var r = rating(film)
        r[question] = answer
        state.ratings[film.id] = r
    }
    func ratingDone(_ film: Film) -> Bool { !rating(film).contains(-1) }

    func posts(for film: Film, spoiler: Bool) -> [Post] {
        (SeedData.samplePosts + state.posts).filter { $0.filmID == film.id && $0.spoiler == spoiler }
    }
    func addPost(_ text: String, film: Film, spoiler: Bool) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        state.posts.append(Post(id: UUID().uuidString, filmID: film.id, author: "Ty", text: clean, spoiler: spoiler, sample: false))
    }

    // MARK: Teorie
    func theories(for film: Film) -> [Theory] { SeedData.theories.filter { $0.filmID == film.id } }
    func vote(_ theory: Theory) -> Bool? { state.votes[theory.id] }
    func setVote(_ theory: Theory, believe: Bool) {
        guard state.resolutions[theory.id] == nil else { return }
        state.votes[theory.id] = believe
    }
    func resolution(_ theory: Theory) -> Bool? { state.resolutions[theory.id] }
    /// Ukázka Studia: Toren uzavře teorii (v ostré verzi přijde ze Supabase).
    func resolve(_ theory: Theory, isTrue: Bool) { state.resolutions[theory.id] = isTrue }

    /// Teorie, kde se hlas uživatele trefil.
    var correctCalls: [Theory] {
        SeedData.theories.filter { t in
            guard let r = state.resolutions[t.id], let v = state.votes[t.id] else { return false }
            return r == v
        }
    }

    // MARK: Odznaky
    struct Badge: Identifiable {
        let id: String
        let name: String
        let symbol: String
        let how: String
        let earned: Bool
    }

    var badges: [Badge] {
        [Badge(id: "vestec", name: "Věštec", symbol: "eye", how: "Trefíš teorii dřív, než ji Toren uzavře.", earned: !correctCalls.isEmpty),
         Badge(id: "tipar", name: "Tipař", symbol: "chart.bar.xaxis", how: "Pošleš první tip na tržby.", earned: !state.tips.isEmpty),
         Badge(id: "premiera", name: "Byl jsem tam", symbol: "ticket", how: "Ťukneš „Viděl jsem“.", earned: !state.seen.isEmpty),
         Badge(id: "kritik", name: "Kritik", symbol: "hand.tap", how: "Dokončíš hodnocení na 3 ťuknutí.",
               earned: state.ratings.values.contains { !$0.contains(-1) })]
    }

    /// Začít znovu (onboarding a prázdný profil).
    func reset() { state = UserState() }

    // MARK: Torenova videa (živé RSS)
    func loadVideos() async {
        if case .loaded = videos {} else { videos = .loading }
        switch demoScreen {
        case "loading":
            return // skeleton zůstane
        case "error":
            try? await Task.sleep(for: .milliseconds(400))
            videos = .failed(FeedError.http(503).localizedDescription)
            return
        default:
            break
        }
        do {
            videos = .loaded(try await Feed.load())
        } catch {
            videos = .failed(error.localizedDescription)
        }
    }

    /// Torenova videa k filmu podle klíčových slov v titulku.
    func videos(for film: Film) -> [Video] {
        guard case .loaded(let all) = videos else { return [] }
        return all.filter { v in film.keywords.contains { v.title.lowercased().contains($0) } }
    }

    /// Kam má demo po startu navigovat (záložka Dnes).
    var demoRoute: [Route] {
        let doom = "avengers-doomsday"
        switch demoScreen ?? "" {
        case "detail", "detail-seen", "detail-spoilers": return [.film(doom)]
        case "theories", "theories-closed": return [.film(doom), .theories(doom)]
        default: return []
        }
    }

    /// Záložka po startu dema.
    var demoTab: Int {
        switch demoScreen ?? "" {
        case "calendar", "calendar-empty": return 1
        case "tips", "tips-empty": return 2
        case "profile", "profile-empty": return 3
        default: return 0
        }
    }
}
