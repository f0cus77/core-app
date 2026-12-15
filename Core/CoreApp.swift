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

/// Nativní TabView – na iOS 26 dostane tab bar Liquid Glass od systému.
struct RootView: View {
    @State private var tab = 0

    var body: some View {
        TabView(selection: $tab) {
            Tab("Dnes", systemImage: "film.stack", value: 0) { TodayView() }
            Tab("Kalendář", systemImage: "calendar", value: 1) { LaterScreen(title: "Kalendář premiér") }
            Tab("Tipy", systemImage: "chart.bar.xaxis", value: 2) { LaterScreen(title: "Tipovačka a žebříček") }
            Tab("Profil", systemImage: "person.crop.circle", value: 3) { LaterScreen(title: "Profil a odznaky") }
        }
        .tint(Theme.ink)
        .sensoryFeedback(.selection, trigger: tab)
    }
}

/// Obrazovky fáze 2. Ve fázi 1 jen poctivé místo pro ně.
private struct LaterScreen: View {
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(Theme.display(44))
                .textCase(.uppercase)
                .foregroundStyle(Theme.ink)
            Text("[obrazovka ve fázi 2]")
                .font(.body)
                .foregroundStyle(Theme.muted)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.page)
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
            Text(film.title).caps(16, color: Theme.muted)
            Text(film.tip?.question ?? "")
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.ink)
                .padding(.top, 6)

            Text(Fmt.millions(Int(value)))
                .font(Theme.display(88))
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .animation(Theme.snappy, value: Int(value))
                .padding(.top, 18)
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

            Button {
                store.saveTip(Int(value), for: film)
                Haptics.success()
                dismiss()
            } label: {
                Text("Uložit tip")
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, minHeight: 34)
            }
            .primaryGlass()
            .controlSize(.large)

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

// MARK: - Výběr světů (plný onboarding ve fázi 2)

struct WorldsSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(SeedData.worlds) { world in
                    Toggle(world.name, isOn: Binding(
                        get: { store.worldIDs.contains(world.id) },
                        set: { store.setWorld(world.id, on: $0) }
                    ))
                    .tint(Theme.spot)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.page)
            .navigationTitle("Tvoje světy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Hotovo") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
