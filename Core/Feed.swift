import Foundation

/// Jedno video z veřejného RSS kanálu. RSS nemá délku ani zhlédnutí, takže je appka neukazuje.
struct Video: Identifiable, Hashable {
    let id: String
    let title: String
    let published: Date

    var url: URL { URL(string: "https://www.youtube.com/watch?v=\(id)")! }
    /// hqdefault je 4:3 s černými pruhy; v rámečku 16:9 s výplní se pruhy přesně odříznou.
    var thumbnail: URL { URL(string: "https://i.ytimg.com/vi/\(id)/hqdefault.jpg")! }
}

enum FeedError: LocalizedError {
    case http(Int), empty, offline

    var errorDescription: String? {
        switch self {
        case .http(let code): "YouTube odpověděl chybou \(code)."
        case .empty: "Kanál teď nevrátil žádná videa."
        case .offline: "Telefon je offline."
        }
    }
}

enum Feed {
    static func load(from url: URL = SeedData.rssURL) async throws -> [Video] {
        var request = URLRequest(url: url, cachePolicy: .reloadRevalidatingCacheData, timeoutInterval: 12)
        request.setValue("Core/0.1 (iOS)", forHTTPHeaderField: "User-Agent")
        let result: (Data, URLResponse)
        do {
            result = try await URLSession.shared.data(for: request)
        } catch let error as URLError where error.code == .notConnectedToInternet {
            throw FeedError.offline
        }
        let (data, response) = result
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw FeedError.http(http.statusCode)
        }
        let videos = AtomParser.parse(data)
        guard !videos.isEmpty else { throw FeedError.empty }
        return videos.sorted { $0.published > $1.published }
    }
}

/// Minimální parser Atom feedu YouTube: bere jen <entry> → yt:videoId, title, published.
final class AtomParser: NSObject, XMLParserDelegate {
    private var videos: [Video] = []
    private var inEntry = false
    private var text = ""
    private var id = "", title = "", published = ""
    private let iso: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    static func parse(_ data: Data) -> [Video] {
        let delegate = AtomParser()
        let parser = XMLParser(data: data)
        parser.delegate = delegate
        parser.parse()
        return delegate.videos
    }

    func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?,
                qualifiedName: String?, attributes: [String: String] = [:]) {
        if name == "entry" { inEntry = true; id = ""; title = ""; published = "" }
        text = ""
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) { text += string }

    func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) {
        guard inEntry else { return }
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        switch name {
        case "yt:videoId": id = value
        case "title": title = value
        case "published": published = value
        case "entry":
            inEntry = false
            if !id.isEmpty, !title.isEmpty, let date = iso.date(from: published) {
                videos.append(Video(id: id, title: title, published: date))
            }
        default: break
        }
    }
}
