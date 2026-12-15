import SwiftUI

/// Teorie k filmu. Každá teorie je bublina (někdo ji „řekl“), pod ní věřím / nevěřím.
/// Po premiéře ji Toren ve Studiu uzavře (pravda / omyl). Trefa = odznak Věštec.
struct TheoriesView: View {
    @EnvironmentObject var store: Store
    let film: Film
    @State private var closing: Theory?
    @State private var justEarned = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.gutter) {
                Caption(fill: Theme.spot) {
                    Text("Věříš tomu? Hlasuj teď. Po premiéře Toren řekne, kdo měl pravdu.")
                        .font(Theme.letter(21, relativeTo: .title3))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if !store.correctCalls.isEmpty {
                    VestecBanner(count: store.correctCalls.count)
                        .transition(.opacity.combined(with: .scale(scale: 0.97)))
                }

                let list = store.theories(for: film)
                if list.isEmpty {
                    Text("K filmu zatím žádná teorie. Založí ji Toren ve Studiu.")
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted)
                        .panel()
                }
                ForEach(list) { theory in
                    TheoryCard(theory: theory, onClose: { closing = theory })
                }

                Text("Torenovy teorie jsou zatím jen `[Torenova teorie]` s odkazem na jeho video. Komunitní teorie jsou ukázka.")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
                    .padding(.top, 6)
            }
            .padding(.horizontal, Theme.margin)
            .padding(.bottom, 32)
        }
        .background(Theme.page)
        .navigationTitle("Teorie")
        .navigationBarTitleDisplayMode(.inline)
        .animation(Theme.smooth, value: store.correctCalls.count)
        .confirmationDialog("Ukázka Studia: jak to dopadlo?", isPresented: Binding(get: { closing != nil }, set: { if !$0 { closing = nil } }),
                            titleVisibility: .visible) {
            Button("Pravda") { close(true) }
            Button("Omyl") { close(false) }
            Button("Zrušit", role: .cancel) { closing = nil }
        } message: {
            Text("V ostré verzi teorii uzavírá Toren ve svém panelu Studio. Tady si to můžeš vyzkoušet.")
        }
    }

    private func close(_ value: Bool) {
        guard let theory = closing else { return }
        let before = store.correctCalls.count
        withAnimation(Theme.snappy) { store.resolve(theory, isTrue: value) }
        if store.correctCalls.count > before { Haptics.success() }
        closing = nil
    }
}

private struct TheoryCard: View {
    @EnvironmentObject var store: Store
    let theory: Theory
    let onClose: () -> Void

    var body: some View {
        let vote = store.vote(theory)
        let result = store.resolution(theory)
        VStack(alignment: .leading, spacing: 10) {
            Bubble {
                VStack(alignment: .leading, spacing: 6) {
                    if let video = theory.torenVideo {
                        Text(theory.text)
                            .font(Theme.letter(21, relativeTo: .title3))
                            .foregroundStyle(Theme.ink)
                        Link(destination: URL(string: "https://www.youtube.com/watch?v=\(video.id)")!) {
                            Label("z videa „\(video.title)“", systemImage: "play.rectangle")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                                .multilineTextAlignment(.leading)
                        }
                    } else {
                        Text(theory.text)
                            .font(Theme.letter(21, relativeTo: .title3))
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            HStack(spacing: 6) {
                Text(theory.isToren ? "Toren" : "Komunita").font(.caption.weight(.semibold)).foregroundStyle(Theme.ink)
                if !theory.isToren { SampleTag() }
                Spacer()
                if let result {
                    Stamp(text: result ? "PRAVDA" : "OMYL", filled: vote == result)
                }
            }
            .padding(.leading, 20)

            HStack(spacing: Theme.gutter / 2) {
                ChoicePanel(title: "Věřím", selected: vote == true, enabled: result == nil) {
                    withAnimation(Theme.snappy) { store.setVote(theory, believe: true) }
                }
                ChoicePanel(title: "Nevěřím", selected: vote == false, enabled: result == nil) {
                    withAnimation(Theme.snappy) { store.setVote(theory, believe: false) }
                }
            }

            if let result {
                Text(verdict(result: result, vote: vote))
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.ink)
            } else if vote != nil {
                Button("Ukázka Studia: uzavřít teorii") { onClose() }
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                    .frame(minHeight: 44)
            }
        }
        .panel()
    }

    private func verdict(result: Bool, vote: Bool?) -> String {
        guard let vote else { return "Uzavřeno. Nehlasoval jsi." }
        return vote == result ? "Trefa. Počítá se do odznaku Věštec." : "Tentokrát vedle."
    }
}

/// Odznak Věštec po trefě.
struct VestecBanner: View {
    let count: Int

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "eye")
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.ink)
                .frame(width: 48, height: 48)
                .background(Theme.spot, in: Circle())
                .overlay { Circle().strokeBorder(Theme.ink, lineWidth: Theme.line) }
            VStack(alignment: .leading, spacing: 2) {
                Text("Odznak Věštec").font(Theme.display(26, relativeTo: .title2)).foregroundStyle(Theme.ink)
                Text(count == 1 ? "Trefil jsi 1 teorii dřív, než ji Toren uzavřel." : "Trefil jsi \(count) teorie dřív, než je Toren uzavřel.")
                    .font(.footnote)
                    .foregroundStyle(Theme.ink)
            }
        }
        .panel(padding: 14)
        .accessibilityElement(children: .combine)
    }
}
