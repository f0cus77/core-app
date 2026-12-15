# Core: design spec (brány 0–2)

Demo nativní iOS appky pro fanoušky filmů kolem kanálu Toren (@TorenCZ). Pitch, soukromé demo.
Zadání: `AGENTS/studio/buildy/core-toren.md`. Fáze 1 = tahle spec + hero (obrazovka **Dnes**).

## Brána 0: kontext a reálná data (2026-12-15)

**Kanál** (prohlédnut přes Playwright 1440 a 375 px, `AGENTS/.playwright-mcp/toren-yt-*.png`):
- 109K odběratelů, 1,5K videí, popis „Jsem geek, co rád mluví. Hodně mluví. A většinou o filmech!“
- Banner: pouštní oranžová (Duna), černé kondenzované „TOREN“, hashtag `#DUNAHAJP`. Avatar: terakotový kruh s kresbou.
- Náhledy: velké kondenzované verzálky („REAKCE“, „SAKRA… PROČ?“), bílá a žlutooranžová na fotce.
- Má zapnuté **Join** (členství) a záložku **Community/Posts**. To trochu oslabuje hypotézu z briefu, že komunita žije jen v komentářích. Pro pitch: Core nenahrazuje Community tab, přidává k premiéře tipy, spoilerovou bránu a vyhodnocení.

**Živé RSS:** `channel_id = UC-juNdSdt1DOUo7fx2jA_9w` (ze stránky kanálu, `externalId`).
`https://www.youtube.com/feeds/videos.xml?channel_id=UC-juNdSdt1DOUo7fx2jA_9w` vrací 15 videí. Nejnovější k 15. 12.:
„Jsem ZASE o rok starší.... + rozbor nového Potter traileru?“ (11. 12. 2026). RSS nemá délku videa ani počet zhlédnutí, appka je proto neukazuje.

**Seed data se zdroji** (každý údaj má zdroj i v `Core/SeedData.swift`):

| Údaj | Hodnota | Zdroj |
|---|---|---|
| Avengers: Doomsday, premiéra ČR | 17. 12. 2026 | Forbes.cz (podle briefu; článek „Noví Avengers ještě nejsou v kinech, ale už teď mají předprodeje za miliardu korun“) |
| Duna: Část třetí, premiéra ČR | 17. 12. 2026, **„zatím naplánována“** | Deník.cz, 10. 7. 2026, https://www.denik.cz/kultura/duna-3-trailer/ |
| Srovnání pro tipovačku: Avengers: Endgame, 1. víkend ČR | cca 58 mil. Kč, 344 tis. diváků (2019) | ČT24, 29. 4. 2019 (graf podle Kinomaniaku) |
| Skutečné tržby Doomsday | `[placeholder]` | UFD je zveřejní po víkendu |

Bez zdroje nic: žádné počty tipů, žádné průměry komunity, žádné citace Torena. Komunitní obsah (fáze 2) bude označený štítkem **ukázka**.

**Pipeline** převzatá z Radaru (jen pipeline, ne vzhled): XcodeGen → GitHub Actions `macos-15` → nepodepsaná `.ipa` + screenshoty ze simulátoru přes `-demo -screen <název>`.
Radar má bílý papír, SF Rounded, modrý akcent a vlastní plovoucí lištu. Core nic z toho nepřebírá.

**Reference z `ui-ux-pro-max-nlb`:** pro „cinema / entertainment dark“ databáze vrací tmavě modrou + zlatou (`#0F0F23` / `#CA8A04`) nebo černou + červenou (OTT) a Inter. Přesně tohle je generická filmová appka, beru to jako baseline, od které se odrážím (brána 2).

## Brána 1: spec

**Vzhled (jedna věta):** tištěný program kina na pouštním písku: obří kondenzovaná typografie místo plakátů, teplý papír ve dne a teplá tma kinosálu v noci, jedna oranžová z Torenovy Duny jen na tom, co se dá udělat teď.

**Podpisový prvek:** **Osa premiéry.** Vodorovná linka se čtyřmi zastávkami životního cyklu filmu: *Tipy → Premiéra → 1. víkend → Čísla UFD*. Hotové zastávky plné inkoustem, aktuální jako oranžová pilulka s popiskem, budoucí jen obrys. Opakuje se na Dnes, v detailu filmu, v tipovačce a v kalendáři. Je to „premiéra jako událost“ nakreslená jednou čarou.

**Tokeny** (`Core/Theme.swift`, dynamické barvy světlý/tmavý):

| Token | Světlý („písek“) | Tmavý („sál“) | Pozn. |
|---|---|---|---|
| ground | `#F1EADF` | `#14100C` | nikdy čistá bílá ani #000 |
| surface | `#FAF6EF` | `#1E1914` | papírový blok tipovačky |
| surface2 | `#E7DFD2` | `#2A231C` | skeleton, prázdná místa |
| line | ink 12 % | ink 14 % | vlasové linky 1 px |
| ink | `#1A140E` | `#F4EDE3` | 15,3 : 1 / 16,3 : 1 |
| muted | `#685C4F` | `#A79A8B` | 5,4 : 1 / 6,9 : 1 |
| **accent** (Arrakis) | `#F08C21` | `#FF9A33` | jen výplň; text na něm vždy ink (7,4 : 1) |
| accentInk | `#9A4A06` | `#FF9A33` | oranžový text, jen velký nebo tučný |
| alert | `#A8321F` | `#FF8A70` | jen chyby |

- **Písma:** *Big Shoulders Display* (OFL, ExtraBold 800 a SemiBold 600, staticky vyříznuté z variabilního) pro titulky, odpočet a štítky ve verzálkách. *SF Pro* (systém) pro čtený text kvůli Dynamic Type a češtině. Bez mono, bez SF Rounded.
- **Čísla odpočtu:** Big Shoulders nemá `tnum`, číslice proto sedí v pevně širokých rámečcích, aby text při změně neposkakoval.
- **Radius:** 6 (štítky), 18 (bloky a náhledy), kapsle (tlačítka, Liquid Glass).
- **Pohyb:** `snappy` (response 0,3, damping 0,86) na stisk a přepnutí stavů, `smooth` (0,45, 1,0) na příchod bloků, `.numericText()` na změnu číslic odpočtu. Nic se nepohybuje samo od sebe. Reduce Motion vypíná posuny, zůstává jen prolnutí.
- **Sklo:** jen nativní Liquid Glass iOS 26: tab bar, toolbar tlačítko „Světy“, `.glassProminent` tlačítko tipu. Bloky obsahu jsou matný papír s vlasovou linkou, žádné vlastní rozmazání.

**Hierarchie obrazovky Dnes:**
1. **Odpočet do nejbližší premiéry** ve tvých světech (největší prvek, 96 pt). Nad ním název filmu, pod ním osa premiéry.
2. **Otevřená tipovačka** k tomu filmu: otázka, srovnání se zdrojem a jediné oranžové tlačítko na obrazovce „Tipnout si“.
3. **Nejnovější video od Torena** z živého RSS, ťuknutím do YouTube.
(Fáze 2 pod tím: „Co vidět předtím“.)

**Stavy hera:**
- **empty:** ve zvolených světech není ohlášená premiéra (např. jen Harry Potter). Velký text „Ve tvých světech teď nic nepremiéruje“, tlačítko „Přidat světy“, pod tím nejbližší premiéra mimo tvoje světy jako náznak. Video od Torena zůstává.
- **loading:** premiéra je lokální a ukáže se hned. Video má skeleton ve tvaru náhledu a dvou řádků titulku.
- **error (RSS nedostupné):** chyba přímo v bloku videa: co se stalo, že zbytek appky funguje offline, a „Zkusit znovu“. Žádný toast.
- **1 položka / typický stav:** jedna premiéra a otevřená tipovačka. Typicky jich je víc ve stejný den (17. 12. Doomsday i Duna), druhá se ukáže jako řádek „Ve stejný den“.
- **heavy:** dlouhé české titulky videí (2 řádky, pak výpustka), velký Dynamic Type (screen `today-xl`), po tipu stav „Tvůj tip“.
- **tipped:** místo tlačítka zápis „Tvůj tip: 64 mil. Kč“ s možností změnit do uzávěrky.

## Brána 2: generic-baseline test

**Defaultní AI filmová appka by na téhle obrazovce měla:**
- karusel plakátů přes celou šířku s tmavým přechodem a nadpisem „Trending now“,
- tmavě modrou nebo černou s zlatým či červeným akcentem a Inter nebo SF všude,
- řady stejných karet s plakáty „Popular / Upcoming / Top rated“ s hvězdičkami,
- odpočet jako čtyři stejné svítící boxy DNY / HODINY / MINUTY / SEKUNDY,
- vlastní glassmorphism (rozmazané karty) na všem a „Welcome back 👋“ nahoře.

**Moje verze se liší tím, že:**
1. **Žádné plakáty, typografický program.** Nemáme práva ani TMDB klíč a hlavně: premiéra je datum, ne obrázek. Film je obří kondenzovaný titulek jako na tištěném programu kina.
2. **Struktura podle toho, co má fanoušek udělat teď, ne podle katalogu.** Osa premiéry říká, ve které fázi film je (tipuj / jdi do kina / čekej na čísla) a obrazovka podle ní mění hlavní akci. Žádné řady „Popular“.
3. **Odpočet je jedna věta v obřím písmu** („1 d 06 h 59 min“), ne čtyři boxy. Sekundy se ukazují až poslední den. Po premiéře se změní na „V kinech“ a otázku „Viděl jsi?“.
4. **Paleta z Torenova vlastního světa:** pouštní oranžová a písek z jeho banneru `#DUNAHAJP`. Výchozí je světlý papír, tmavý je teplá tma sálu, ne navy.
5. **Toren je člověk, ne řada obsahu.** Jeho nejnovější video je jeden blok se skutečným titulkem z RSS a poctivou chybou, když RSS neodpoví.
6. **Sklo jen tam, kde ho dává iOS** (tab bar, toolbar, hlavní tlačítko). Obsah je matný papír s vlasovou linkou.

## Brána 3: pořadí stavby
Tokeny (`Theme.swift`) → komponenty (`Components.swift`: Osa premiéry, Odpočet, Blok videa) → obrazovka (`TodayView.swift`).

## Demo režim (screenshoty ze simulátoru)
`-demo -screen <název>`: `today`, `tipped`, `empty`, `loading`, `error`, `today-xl` (velký Dynamic Type).
V demu je čas pevně 15. 12. 2026 18:00 (Praha), aby odpočet na screenshotech seděl. RSS je i v demu živé, jen `loading` a `error` stav vynutí.
