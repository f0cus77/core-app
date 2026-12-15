import SwiftUI

/// Stav appky. Fáze 1: lokální seed data + živé RSS. Supabase až po schválení.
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
    @Published var worldIDs: Set<String>
    /// Tipy uložené v telefonu: id filmu → mil. Kč.
    @Published var tips: [String: Int]

    init() {
        let defaults = UserDefaults.standard
        let saved = defaults.string(forKey: "worlds")
        worldIDs = Set((saved ?? "mcu,duna").split(separator: ",").map(String.init))
        tips = (defaults.dictionary(forKey: "tips") as? [String: Int]) ?? [:]

        if demo {
            // Demo nesahá na uložená data a má pevné výchozí stavy.
            worldIDs = demoScreen == "empty" ? ["hp"] : ["mcu", "duna"]
            tips = demoScreen == "tipped" ? ["avengers-doomsday": 64] : [:]
        }
    }

    /// V demu pevně 15. 12. 2026 17:41 (Praha), aby odpočet na screenshotech seděl.
    func now(_ real: Date) -> Date {
        demo ? SeedData.day(2026, 12, 15, hour: 17, minute: 41) : real
    }

    // MARK: Premiéry
    var myFilms: [Film] { SeedData.films.filter { worldIDs.contains($0.worldID) } }

    /// Nejbližší premiéra ve zvolených světech, která ještě neskončila (premiéra + 4 dny prvního víkendu).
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

    /// Další filmy se stejným dnem premiéry (17. 12.: Doomsday i Duna).
    func sameDay(as film: Film) -> [Film] {
        myFilms.filter { $0.id != film.id && Calendar.current.isDate($0.czRelease, inSameDayAs: film.czRelease) }
    }

    func setWorld(_ id: String, on: Bool) {
        if on { worldIDs.insert(id) } else { worldIDs.remove(id) }
        guard !demo else { return }
        UserDefaults.standard.set(worldIDs.sorted().joined(separator: ","), forKey: "worlds")
    }

    func saveTip(_ millions: Int, for film: Film) {
        tips[film.id] = millions
        guard !demo else { return }
        UserDefaults.standard.set(tips, forKey: "tips")
    }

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
}
