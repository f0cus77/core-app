import SwiftUI
import UIKit

/// Core – čistá bílá komiksová stránka. Panely s tenkou inkoustovou linkou a bílým gutterem,
/// jedna přímá barva (oranžová z Torenova banneru), bublina jen tam, kde mluví Toren. Spec: DESIGN.md.
enum Theme {
    // MARK: Barvy (jen bílý režim). Kontrasty v DESIGN.md.
    static let page = Color(hex: 0xFFFFFF)
    static let ink = Color(hex: 0x111111)
    static let muted = Color(hex: 0x5E5E5E)
    static let tint = Color(hex: 0xF4F4F2)
    /// Přímá barva – jen výplň (vyprávěcí box, aktuální panel stripu, tlačítko tipu). Text na ní vždy `ink`.
    static let spot = Color(hex: 0xF28C1E)
    static let alert = Color(hex: 0xB3261E)

    // MARK: Linky a rozměry
    static let line: CGFloat = 1.5
    static let panelRadius: CGFloat = 4
    static let gutter: CGFloat = 10
    static let margin: CGFloat = 16

    // MARK: Písma
    /// Big Shoulders Display ExtraBold – názvy filmů a velká čísla.
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .custom("BigShouldersDisplay-ExtraBold", size: size, relativeTo: style)
    }
    /// Patrick Hand – komiksové písmo jen ve vyprávěcích boxech, bublinách a stripu.
    static func letter(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom("PatrickHand-Regular", size: size, relativeTo: style)
    }

    // MARK: Pohyb
    static let snappy = Animation.spring(response: 0.3, dampingFraction: 0.86)
    static let smooth = Animation.spring(response: 0.45, dampingFraction: 1.0)
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}

enum Haptics {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

/// Tvar komiksového panelu: obdélník s malým rohem (tištěný panel, ne karta).
struct PanelShape: InsettableShape {
    var inset: CGFloat = 0
    func path(in rect: CGRect) -> Path {
        RoundedRectangle(cornerRadius: Theme.panelRadius, style: .continuous).path(in: rect.insetBy(dx: inset, dy: inset))
    }
    func inset(by amount: CGFloat) -> PanelShape { PanelShape(inset: inset + amount) }
}

extension View {
    /// Komiksový panel: bílá plocha, inkoustová linka 1,5 pt, žádný stín.
    func panel(padding: CGFloat = 16, fill: Color = Theme.page) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: PanelShape())
            .overlay { PanelShape().strokeBorder(Theme.ink, lineWidth: Theme.line) }
    }

    /// Komiksový štítek (Patrick Hand ve verzálkách).
    func caps(_ size: CGFloat = 16, color: Color = Theme.ink) -> some View {
        self.font(Theme.letter(size, relativeTo: .footnote))
            .textCase(.uppercase)
            .tracking(0.6)
            .foregroundStyle(color)
    }

    /// Hlavní akce: nativní Liquid Glass (iOS 26) v přímé barvě, jinak systémové tlačítko.
    @ViewBuilder func primaryGlass() -> some View {
        if #available(iOS 26.0, *) {
            self.buttonStyle(.glassProminent).tint(Theme.spot)
        } else {
            self.buttonStyle(.borderedProminent).tint(Theme.spot)
        }
    }

    /// Vedlejší akce: nativní sklo bez barvy.
    @ViewBuilder func secondaryGlass() -> some View {
        if #available(iOS 26.0, *) {
            self.buttonStyle(.glass).tint(Theme.ink)
        } else {
            self.buttonStyle(.bordered).tint(Theme.ink)
        }
    }

    /// Příchod panelu při prvním zobrazení, po sobě jako čtení stránky. Reduce Motion = jen prolnutí.
    func arrive(_ index: Int) -> some View { modifier(Arrive(index: index)) }
}

private struct Arrive: ViewModifier {
    let index: Int
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduce

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduce ? 0 : 8)
            .onAppear {
                guard !shown else { return }
                withAnimation(Theme.smooth.delay(Double(min(index, 6)) * 0.05)) { shown = true }
            }
    }
}
