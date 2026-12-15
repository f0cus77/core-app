# Předání: Core × Toren (brána 5), 2026-12-15

Soukromé demo, nic není nasazené ani poslané Torenovi. Repo `f0cus77/core-app` je veřejné kvůli free macOS buildům (Matouš: „musis udelat to repo free at github neuctuje za mac“).

## Co je hotové

**iOS (SwiftUI, iOS 26 SDK, XcodeGen, build přes GitHub Actions `macos-15`, Xcode 26.3)**
- Onboarding (výběr světů), Dnes (hero), Detail filmu, Teorie, Tipovačka, Kalendář, Profil, sheety „Tipnout si“ a „Tvoje světy“.
- Detail: „Viděl jsem“ (s potvrzením, před premiérou jako předpremiéra) → spoilerová brána, hodnocení na 3 ťuknutí, diskuze bez spoilerů a se spoilery (vlastní příspěvek se uloží v telefonu), teorie, „Co vidět předtím“ = Torenova videa z RSS podle názvu filmu.
- Teorie: věřím / nevěřím, uzavření pravda / omyl, odznak Věštec. V appce uzavírá teorii tlačítko „Ukázka Studia“ (v ostré verzi to dělá Toren ve Studiu).
- Tok na 60 s jde projít offline: onboarding → Dnes → tip → detail → Viděl jsem → spoilery → hlas → Ukázka Studia uzavře → Věštec. Všechno je lokální (`UserDefaults`), RSS při offline ukáže chybu jen v bloku videa.
- `.ipa`: `C:\Users\matou\OneDrive\Plocha\iPhone\Core\Core.ipa` (nepodepsaná, pro Impactor).

**Web (Next.js 16, `web/`, jen lokálně)**
- `/tip/[id]` sdílecí stránka tipovačky, `/teorie/[id]` sdílecí stránka teorie, `/studio` panel pro Torena (založit a uzavřít teorii, zadat tržby se zdrojem), rozcestník `/` a 404.
- Stav v `localStorage` (nic se neodesílá). `npm run build` a `npm run lint` prošly.

## Brány

| Brána | Stav |
|---|---|
| 0 kontext | prošla (kanál přes Playwright, živé RSS, zdroje dat) |
| 1–2 spec a baseline | prošly, přepsané po změně směru na bílý komiks (`DESIGN.md`), web jako rozšíření systému |
| 3 pořadí stavby | tokeny → komponenty → obrazovky |
| 4 screenshoty | iOS: 21 stavů ze simulátoru iPhone 17 Pro (`screens/*.png`), web: 12 stavů × 1440 a 375 px (`screens/web/`). Lighthouse mobil `/tip/avengers-doomsday`: výkon 100, přístupnost 100, best practices 100, SEO 60 (záměrně `noindex`). Konzole webu čistá (jen očekávaná 404 na testovací adrese), bez vodorovného přetečení. |
| 5 předání | tenhle soubor |

## gstack
- **/review** (změny od commitu hera `43cbc14`): 5 informativních nálezů, 0 kritických. 4 opravené: demo cesta jen při prvním zobrazení, popisek videa u vlastní teorie, CI ignoruje změny webu, konce řádků LF. Neopraveno, viz níž: tržby před premiérou.
  Specialisté, adversariální průchod a outside voice neběžely: builder jako subagent nemá nástroj Agent. Review jsem dělal sám podle checklistu.
- **/qa** (lokální web, quick): 15 sond (klávesnice, validace, vlastní teorie, sdílení stavu mezi záložkami, `noopener`, tap targety ≥ 44 px). 1 nález opraven: po uložení tipu padal fokus na začátek stránky → teď jde na „Změnit“ (`fix(qa): ISSUE-001`).

## Co jsem ohnul a proč
- **Čistá bílá `#FFFFFF`** jako podklad, i když anti-slop doporučuje ne čistou barvu: Matouš chtěl „nejvíc clean, white mode“.
- **Teorie se v appce uzavírají „Ukázkou Studia“**, aby šel tok na 60 s projít bez backendu. Je to označené jako ukázka.
- **Tab bar je vidět i v detailu**: standardní chování iOS, nechal jsem ho.
- **Tipy komunity a komunitní teorie a příspěvky jsou vymyšlené ukázky**, vždy se štítkem UKÁZKA. Čísla v žebříčku (45–80 mil. Kč) nejsou skutečné tipy.

## Co ověřené není
- Instalace `.ipa` přes Impactor na skutečný iPhone a chování na malém iPhonu (SE) a iPadu.
- Interaktivní průchod tokem v simulátoru: screenshoty jsou demo stavy (`-demo -screen`), klikání jsem neověřil. Ověřené je to, že se to zkompiluje a že každý stav vypadá správně.
- VoiceOver a Dynamic Type mimo hero (`today-xl`).
- Datum Duny v ČR je „zatím plánované“ (Deník.cz, 10. 7. 2026). Jeden zdroj (sortiraparis) uvádí 16. 12. Datum Doomsday 17. 12. je z briefu (Forbes.cz). Článek jsem přečetl jen v titulku.
- Web: Studio dovolí zadat tržby i před premiérou (demo to potřebuje). V ostré verzi by se to mělo zamknout do konce prvního víkendu.
- Web běží jen lokálně (`cd web && npm run build && npx next start`). Vercel ani nic veřejného.
- Odhad „do hodiny týdně“ ve Studiu je odhad, neměřený. Je tak i označený.

## Otevřené otázky
- Tipovačka v Kč, nebo v počtu diváků? Zatím Kč (otázka bez odpovědi).
- Odkaz do App Store na webu je `[placeholder]`.
