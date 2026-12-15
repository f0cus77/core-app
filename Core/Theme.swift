import SwiftUI
import UIKit

/// Core – tištěný program kina na pouštním písku. Teplý papír ve dne, teplá tma sálu v noci,
/// jedna oranžová (Arrakis) jen na tom, co se dá udělat teď. Spec: DESIGN.md.
enum Theme {
    // MARK: Barvy (světlý / tmavý). Kontrasty spočítané v DESIGN.md.
    static let ground = dynamic(0xF1EADF, 0x14100C)
    static let surface = dynamic(0xFAF6EF, 0x1E1914)
    static let surface2 = dynamic(0xE7DFD2, 0x2A231C)
    static let ink = dynamic(0x1A140E, 0xF4EDE3)
    static let muted = dynamic(0x685C4F, 0xA79A8B)
    static let line = Color(uiColor: UIColor { t in
        t.userInterfaceStyle == .dark ? UIColor(hex: 0xF4EDE3, alpha: 0.14) : UIColor(hex: 0x1A140E, alpha: 0.12)
    })
    /// Arrakis – jen výplň (tlačítko tipu, aktuální zastávka osy). Text na ní je vždy `onAccent`.
    static let accent = dynamic(0xF08C21, 0xFF9A33)
    static let onAccent = Color(uiColor: UIColor(hex: 0x1A140E))
    /// Oranžový text – jen velký nebo tučný.
    static let accentInk = dynamic(0x9A4A06, 0xFF9A33)
    static let alert = dynamic(0xA8321F, 0xFF8A70)

    // MARK: Písma
    /// Big Shoulders Display – titulky, odpočet, štítky. Škáluje s Dynamic Type podle `relativeTo`.
    static func display(_ size: CGFloat, _ weight: DisplayWeight = .extraBold, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .custom(weight.rawValue, size: size, relativeTo: style)
    }
    enum DisplayWeight: String {
        case extraBold = "BigShouldersDisplay-ExtraBold"
        case semiBold = "BigShouldersDisplay-SemiBold"
    }

    // MARK: Tvary a pohyb
    static let radiusTag: CGFloat = 6
    static let radiusBlock: CGFloat = 18
    static let snappy = Animation.spring(response: 0.3, dampingFraction: 0.86)
    static let smooth = Animation.spring(response: 0.45, dampingFraction: 1.0)

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }
}

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
    }
}

enum Haptics {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

extension View {
    /// Štítek ve verzálkách (Big Shoulders SemiBold, prostrkaný).
    func caps(_ color: Color = Theme.muted) -> some View {
        self.font(Theme.display(15, .semiBold, relativeTo: .footnote))
            .textCase(.uppercase)
            .tracking(1.1)
            .foregroundStyle(color)
    }

    /// Matný papírový blok s vlasovou linkou. Žádné vlastní sklo.
    func paper(padding: CGFloat = 18) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.radiusBlock, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.radiusBlock, style: .continuous)
                    .strokeBorder(Theme.line, lineWidth: 1)
            }
    }

    /// Hlavní akce: nativní Liquid Glass (iOS 26), jinak systémové tlačítko.
    @ViewBuilder func primaryGlass() -> some View {
        if #available(iOS 26.0, *) {
            self.buttonStyle(.glassProminent).tint(Theme.accent)
        } else {
            self.buttonStyle(.borderedProminent).tint(Theme.accent)
        }
    }

    /// Vedlejší akce: nativní sklo bez barvy.
    @ViewBuilder func secondaryGlass() -> some View {
        if #available(iOS 26.0, *) {
            self.buttonStyle(.glass)
        } else {
            self.buttonStyle(.bordered)
        }
    }

    /// Příchod bloku při prvním zobrazení. Reduce Motion = jen prolnutí.
    func arrive(_ index: Int) -> some View { modifier(Arrive(index: index)) }
}

private struct Arrive: ViewModifier {
    let index: Int
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduce

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduce ? 0 : 10)
            .onAppear {
                guard !shown else { return }
                withAnimation(Theme.smooth.delay(Double(min(index, 6)) * 0.05)) { shown = true }
            }
    }
}
