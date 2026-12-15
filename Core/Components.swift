import SwiftUI

// MARK: - Formátování (česky, čas Prahy)

enum Fmt {
    private static func formatter(_ pattern: String) -> DateFormatter {
        let f = DateFormatter()
        f.locale = Locale(identifier: "cs_CZ")
        f.timeZone = SeedData.prague
        f.dateFormat = pattern
        return f
    }
    private static let long = formatter("EEEE d. MMMM")
    private static let short = formatter("EEEEEE d. M.")
    private static let dm = formatter("d. M.")
    private static let dayOnly = formatter("d.")
    private static let yearF = formatter("yyyy")
    private static let monthF = formatter("LLLL yyyy")
    private static let dayNum = formatter("d")
    private static let weekdayF = formatter("EEEEEE")

    static func year(_ d: Date) -> String { yearF.string(from: d) }
    /// „prosinec 2026“
    static func month(_ d: Date) -> String { monthF.string(from: d) }
    static func dayNumber(_ d: Date) -> String { dayNum.string(from: d) }
    /// „čt“
    static func weekday(_ d: Date) -> String { weekdayF.string(from: d) }

    /// „úterý 15. prosince“
    static func longDay(_ d: Date) -> String { long.string(from: d) }
    /// „čt 17. 12.“
    static func shortDay(_ d: Date) -> String { short.string(from: d) }
    static func dayMonth(_ d: Date) -> String { dm.string(from: d) }
    /// „17.–20. 12.“
    static func weekend(from d: Date) -> String {
        "\(dayOnly.string(from: d))–\(dm.string(from: d.addingTimeInterval(3 * 86_400)))"
    }

    /// „před 4 dny“
    static func relative(_ d: Date, now: Date = .now) -> String {
        let f = RelativeDateTimeFormatter()
        f.locale = Locale(identifier: "cs_CZ")
        f.unitsStyle = .full
        return f.localizedString(for: d, relativeTo: now)
    }

    /// „1 d 6 h“ / „5 h 12 min“ / „12 min“ – krátký zbývající čas.
    static func remaining(_ seconds: TimeInterval) -> String {
        let s = max(0, Int(seconds))
        let d = s / 86_400, h = (s % 86_400) / 3_600, m = (s % 3_600) / 60
        if d > 0 { return "\(d) d \(h) h" }
        if h > 0 { return "\(h) h \(m) min" }
        return "\(m) min"
    }

    /// „58 mil. Kč“
    static func millions(_ n: Int) -> String { "\(n) mil.\u{00A0}Kč" }
}

// MARK: - Vyprávěcí box: odpočet jako komiksové vyprávění („Už za 1 den, 6 hodin a 59 minut…“)

struct CountdownCaption: View {
    let release: Date
    let now: Date

    /// Části věty: (číslo, slovo). Sekundy až poslední den.
    private var parts: [(Int, String)] {
        let s = max(0, Int(release.timeIntervalSince(now)))
        let d = s / 86_400, h = (s % 86_400) / 3_600, m = (s % 3_600) / 60, sec = s % 60
        if d > 0 {
            return [(d, Plural.cs(d, "den", "dny", "dní")), (h, Plural.cs(h, "hodinu", "hodiny", "hodin")),
                    (m, Plural.cs(m, "minutu", "minuty", "minut"))]
        }
        return [(h, Plural.cs(h, "hodinu", "hodiny", "hodin")), (m, Plural.cs(m, "minutu", "minuty", "minut")),
                (sec, Plural.cs(sec, "sekundu", "sekundy", "sekund"))]
    }

    private var sentence: String {
        if release <= now { return "Už je v kinech." }
        let p = parts.map { "\($0.0) \($0.1)" }
        return "Už za \(p[0]), \(p[1]) a \(p[2])…"
    }

    var body: some View {
        styled
            .fixedSize(horizontal: false, vertical: true)
            .contentTransition(.numericText(countsDown: true))
            .animation(Theme.snappy, value: sentence)
            .accessibilityLabel(sentence)
    }

    /// Čísla v Big Shoulders, slova komiksovým písmem.
    private var styled: Text {
        guard release > now else { return word("Už je v kinech.") }
        var text = word("Už za ")
        for (i, part) in parts.enumerated() {
            text = text + number(part.0) + word(" \(part.1)" + (i == 0 ? ", " : i == 1 ? " a " : "…"))
        }
        return text
    }

    private func word(_ s: String) -> Text {
        Text(s).font(Theme.letter(23, relativeTo: .title2)).foregroundStyle(Theme.ink)
    }
    private func number(_ n: Int) -> Text {
        Text("\(n)").font(Theme.display(42, relativeTo: .title)).foregroundStyle(Theme.ink)
    }
}

enum Plural {
    /// Česká množná čísla: 1 → one, 2–4 → few, jinak → many.
    static func cs(_ n: Int, _ one: String, _ few: String, _ many: String) -> String {
        n == 1 ? one : (2...4).contains(n) ? few : many
    }
}

/// Vyprávěcí box: obdélník s inkoustovou linkou. `fill` = přímá barva jen u odpočtu.
struct Caption<Content: View>: View {
    var fill: Color = Theme.page
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(fill)
            .overlay { Rectangle().strokeBorder(Theme.ink, lineWidth: Theme.line) }
    }
}

// MARK: - Pás premiéry (podpisový prvek): strip ze čtyř panelů

struct PremiereStrip: View {
    let film: Film
    let now: Date

    struct Stop { let name: String; let detail: String }

    private var stops: [Stop] {
        [Stop(name: "Tipy", detail: "do \(Fmt.dayMonth(film.czRelease.addingTimeInterval(-1)))"),
         Stop(name: "Premiéra", detail: Fmt.shortDay(film.czRelease)),
         Stop(name: "1. víkend", detail: Fmt.weekend(from: film.czRelease)),
         Stop(name: "Čísla UFD", detail: film.tip?.actualMillions == nil ? "po víkendu" : "venku")]
    }

    /// Ve kterém panelu film právě je.
    var current: Int {
        let start = film.czRelease
        if now < start { return 0 }
        if Calendar.current.isDate(now, inSameDayAs: start) { return 1 }
        if now < start.addingTimeInterval(4 * 86_400) { return 2 }
        return 3
    }

    var body: some View {
        HStack(spacing: Theme.gutter / 2) {
            ForEach(Array(stops.enumerated()), id: \.offset) { i, stop in
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 0) {
                        Text(stop.name)
                            .caps(15, color: i <= current ? Theme.ink : Theme.muted)
                        Spacer(minLength: 2)
                        if i < current {
                            Image(systemName: "checkmark")
                                .font(.caption2.weight(.heavy))
                                .foregroundStyle(Theme.ink)
                        }
                    }
                    Text(stop.detail)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(i == current ? Theme.ink : Theme.muted)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 8)
                .padding(.vertical, 9)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(i == current ? Theme.spot : Theme.page, in: PanelShape())
                .overlay { PanelShape().strokeBorder(i <= current ? Theme.ink : Theme.muted.opacity(0.6), lineWidth: Theme.line) }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Pás premiéry. Teď: \(stops[current].name), \(stops[current].detail).")
    }
}

// MARK: - Řečová bublina (jen když někdo opravdu mluví)

/// Ovál s ocáskem dole vlevo. Jedna obrysová cesta (sjednocená), takže mezi bublinou a ocáskem není čára.
struct BubbleShape: Shape {
    var tail: CGFloat = 14

    func path(in rect: CGRect) -> Path {
        let body = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height - tail)
        let bubble = Path(roundedRect: body, cornerRadius: min(26, body.height / 2), style: .continuous)
        var pointer = Path()
        let x = rect.minX + 34
        pointer.move(to: CGPoint(x: x, y: body.maxY - 4))
        pointer.addLine(to: CGPoint(x: x + 24, y: body.maxY - 4))
        pointer.addLine(to: CGPoint(x: x - 4, y: rect.maxY))
        pointer.closeSubpath()
        return bubble.union(pointer)
    }
}

struct Bubble<Content: View>: View {
    var stroke: Color = Theme.ink
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 12 + 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.page, in: BubbleShape())
            .overlay { BubbleShape().stroke(stroke, style: StrokeStyle(lineWidth: Theme.line, lineJoin: .round)) }
    }
}

// MARK: - Skeleton

struct SkeletonBlock: View {
    var height: CGFloat
    var width: CGFloat? = nil
    @State private var dim = false
    @Environment(\.accessibilityReduceMotion) private var reduce

    var body: some View {
        RoundedRectangle(cornerRadius: 3, style: .continuous)
            .fill(Theme.tint)
            .frame(width: width, height: height)
            .frame(maxWidth: width == nil ? .infinity : nil, alignment: .leading)
            .opacity(dim ? 0.5 : 1)
            .onAppear {
                guard !reduce else { return }
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { dim = true }
            }
    }
}
