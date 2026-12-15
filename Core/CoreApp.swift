import SwiftUI
import UIKit

@main
struct CoreApp: App {
    @StateObject private var store = Store()

    init() {
        // Velký titulek navigace v Big Shoulders, škálovaný s Dynamic Type.
        let ink = UIColor(red: 0x11 / 255, green: 0x11 / 255, blue: 0x11 / 255, alpha: 1)
        if let big = UIFont(name: "BigShouldersDisplay-ExtraBold", size: 46) {
            UINavigationBar.appearance().largeTitleTextAttributes = [
                .font: UIFontMetrics(forTextStyle: .largeTitle).scaledFont(for: big), .foregroundColor: ink]
        }
        if let small = UIFont(name: "BigShouldersDisplay-ExtraBold", size: 22) {
            UINavigationBar.appearance().titleTextAttributes = [
                .font: UIFontMetrics(forTextStyle: .headline).scaledFont(for: small), .foregroundColor: ink]
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(Theme.ink)
                .preferredColorScheme(.light)
        }
    }
}

/// Onboarding při prvním spuštění, pak nativní TabView (na iOS 26 Liquid Glass od systému).
struct RootView: View {
    @EnvironmentObject var store: Store
    @State private var tab = 0

    var body: some View {
        Group {
            if store.state.onboarded {
                TabView(selection: $tab) {
                    Tab("Dnes", systemImage: "film.stack", value: 0) { TodayView() }
                    Tab("Kalendář", systemImage: "calendar", value: 1) { CalendarView() }
                    Tab("Tipy", systemImage: "chart.bar.xaxis", value: 2) { TipsView() }
                    Tab("Profil", systemImage: "person.crop.circle", value: 3) { ProfileView() }
                }
                .tint(Theme.ink)
                .sensoryFeedback(.selection, trigger: tab)
                .transition(.opacity)
            } else {
                OnboardingView()
                    .transition(.opacity)
            }
        }
        .animation(Theme.smooth, value: store.state.onboarded)
        .onAppear { if store.demo { tab = store.demoTab } }
    }
}

// MARK: - Onboarding: výběr světů

struct OnboardingView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.gutter) {
                Text("CORE")
                    .font(Theme.display(64, relativeTo: .largeTitle))
                    .foregroundStyle(Theme.ink)
                    .padding(.top, 24)
                Caption(fill: Theme.spot) {
                    Text("Premiéra jako událost. Tipni si, odpočítávej, po kině odemkni spoilery a uvidíš, jestli jsi měl pravdu.")
                        .font(Theme.letter(21, relativeTo: .title3))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text("Které světy sleduješ?")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Theme.ink)
                    .padding(.top, 14)
                Text("Podle nich ti ukážu odpočet, tipovačky a kalendář. Změníš je kdykoliv v profilu.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                WorldGrid()
                    .padding(.top, 4)
                Text("Kolem kanálu Toren (YouTube). Neoficiální demo.")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
                    .padding(.top, 6)
            }
            .padding(.horizontal, Theme.margin)
            .padding(.bottom, 24)
        }
        .background(Theme.page)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 6) {
                PrimaryButton(title: store.worldIDs.isEmpty ? "Vyber aspoň jeden svět" : "Pokračovat") {
                    store.finishOnboarding()
                }
                .disabled(store.worldIDs.isEmpty)
            }
            .padding(.horizontal, Theme.margin)
            .padding(.vertical, 10)
            .background(Theme.page)
        }
    }
}

// MARK: - Tip na tržby

struct TipSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    let film: Film
    @State private var value: Double = 58

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Caption(fill: Theme.spot) {
                Text(film.tip?.question ?? "")
                    .font(Theme.letter(22, relativeTo: .title3))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(film.title.uppercased())
                .font(Theme.display(28, relativeTo: .title2))
                .foregroundStyle(Theme.ink)
                .padding(.top, 14)

            Text(Fmt.millions(Int(value)))
                .font(Theme.display(84))
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .animation(Theme.snappy, value: Int(value))
                .padding(.top, 8)
                .accessibilityHidden(true)

            Slider(value: $value, in: 5...150, step: 1) {
                Text("Tip v milionech korun")
            } minimumValueLabel: {
                Text("5").font(.caption).foregroundStyle(Theme.muted)
            } maximumValueLabel: {
                Text("150").font(.caption).foregroundStyle(Theme.muted)
            }
            .tint(Theme.spot)
            .accessibilityValue(Fmt.millions(Int(value)))
            .sensoryFeedback(.selection, trigger: Int(value) / 5)

            if let round = film.tip {
                Text("\(round.comparison) · zdroj \(round.comparisonSource)")
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                    .padding(.top, 10)
            }

            Spacer(minLength: 20)

            PrimaryButton(title: store.tips[film.id] == nil ? "Uložit tip" : "Změnit tip") {
                store.saveTip(Int(value), for: film)
                Haptics.success()
                dismiss()
            }

            Text("Tip se uloží jen v telefonu. Uzávěrka při premiéře.")
                .font(.caption)
                .foregroundStyle(Theme.muted)
                .frame(maxWidth: .infinity)
                .padding(.top, 10)
        }
        .padding(24)
        .presentationDetents([.medium, .large])
        .presentationBackground(Theme.page)
        .onAppear { value = Double(store.tips[film.id] ?? film.tip?.startMillions ?? 58) }
    }
}

// MARK: - Výběr světů (sheet)

struct WorldsSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.gutter) {
                    Text("Podle světů se řídí odpočet na Dnes, tipovačky a kalendář.")
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted)
                    WorldGrid()
                }
                .padding(Theme.margin)
            }
            .background(Theme.page)
            .navigationTitle("Tvoje světy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Hotovo") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
