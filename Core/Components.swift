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

// MARK: - Odpočet: jedna věta v obřím písmu, ne čtyři boxy

struct Countdown: View {
    let release: Date
    let now: Date

    private var parts: [(value: String, unit: String)] {
        let s = max(0, Int(release.timeIntervalSince(now)))
        let d = s / 86_400, h = (s % 86_400) / 3_600, m = (s % 3_600) / 60, sec = s % 60
        // Sekundy až poslední den – do té doby by jen znervózňovaly.
        if d > 0 { return [("\(d)", "d"), (two(h), "h"), (two(m), "min")] }
        return [("\(h)", "h"), (two(m), "min"), (two(sec), "s")]
    }

    private func two(_ n: Int) -> String { n < 10 ? "0\(n)" : "\(n)" }

    var body: some View {
        if release <= now {
            Text("V kinech")
                .font(Theme.display(96, relativeTo: .largeTitle))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
        } else {
            ViewThatFits(in: .horizontal) {
                line(96)
                line(80)
                line(64)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Do premiéry zbývá " + parts.map { "\($0.value) \(spoken($0.unit))" }.joined(separator: " "))
        }
    }

    private func line(_ size: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: size * 0.06) {
            ForEach(Array(parts.enumerated()), id: \.offset) { _, part in
                HStack(alignment: .firstTextBaseline, spacing: size * 0.04) {
                    Digits(value: part.value, size: size)
                    Text(part.unit)
                        .font(.custom(Theme.DisplayWeight.semiBold.rawValue, fixedSize: size * 0.3))
                        .foregroundStyle(Theme.muted)
                }
            }
        }
        .fixedSize()
    }

    private func spoken(_ unit: String) -> String {
        switch unit {
        case "d": "dní"
        case "h": "hodin"
        case "min": "minut"
        default: "sekund"
        }
    }
}

/// Číslice v pevně širokých rámečcích (Big Shoulders nemá tabulkové číslice).
private struct Digits: View {
    let value: String
    let size: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(value.enumerated()), id: \.offset) { _, char in
                Text(String(char))
                    .font(.custom(Theme.DisplayWeight.extraBold.rawValue, fixedSize: size))
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText(countsDown: true))
                    .frame(width: size * 0.48)
            }
        }
        .animation(Theme.snappy, value: value)
    }
}

// MARK: - Osa premiéry (podpisový prvek)

/// Tipy → Premiéra → 1. víkend → Čísla UFD. Hotové = plný inkoust, aktuální = oranžová kapsle, budoucí = obrys.
struct PremiereRail: View {
    let film: Film
    let now: Date

    struct Stop { let name: String; let detail: String }

    private var stops: [Stop] {
        [Stop(name: "Tipy", detail: "do \(Fmt.dayMonth(film.czRelease.addingTimeInterval(-1)))"),
         Stop(name: "Premiéra", detail: Fmt.shortDay(film.czRelease)),
         Stop(name: "1. víkend", detail: Fmt.weekend(from: film.czRelease)),
         Stop(name: "Čísla UFD", detail: film.tip?.actualMillions == nil ? "po víkendu" : "zveřejněno")]
    }

    /// Ve které fázi film je.
    var current: Int {
        let start = film.czRelease
        if now < start { return 0 }
        if Calendar.current.isDate(now, inSameDayAs: start) { return 1 }
        if now < start.addingTimeInterval(4 * 86_400) { return 2 }
        return 3
    }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(stops.enumerated()), id: \.offset) { i, stop in
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 6) {
                        marker(i)
                        if i < stops.count - 1 {
                            Rectangle()
                                .fill(i < current ? Theme.ink : Theme.line)
                                .frame(height: i < current ? 2 : 1)
                        }
                    }
                    .frame(height: 16)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(stop.name)
                            .font(Theme.display(16, i == current ? .extraBold : .semiBold, relativeTo: .footnote))
                            .textCase(.uppercase)
                            .foregroundStyle(i <= current ? Theme.ink : Theme.muted)
                        Text(stop.detail)
                            .font(.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Osa premiéry. Teď: \(stops[current].name), \(stops[current].detail).")
    }

    @ViewBuilder private func marker(_ i: Int) -> some View {
        if i == current {
            Capsule()
                .fill(Theme.accent)
                .frame(width: 28, height: 14)
        } else if i < current {
            Circle().fill(Theme.ink).frame(width: 10, height: 10)
        } else {
            Circle().strokeBorder(Theme.muted, lineWidth: 1.5).frame(width: 10, height: 10)
        }
    }
}

// MARK: - Skeleton

struct SkeletonBlock: View {
    var height: CGFloat
    var width: CGFloat? = nil
    var radius: CGFloat = 6
    @State private var dim = false
    @Environment(\.accessibilityReduceMotion) private var reduce

    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(Theme.surface2)
            .frame(width: width, height: height)
            .frame(maxWidth: width == nil ? .infinity : nil, alignment: .leading)
            .opacity(dim ? 0.55 : 1)
            .onAppear {
                guard !reduce else { return }
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { dim = true }
            }
    }
}
