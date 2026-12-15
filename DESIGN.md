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

## Změna směru (2026-12-15, Matouš doslova)
„udelej desing oc nejvic clean a klidne v trochu comic style art designu white mode“.
První směr („program kina na písku“, světlý i tmavý) je opuštěný. Brány 1 a 2 níže jsou přepsané celé, včetně struktury a podpisového prvku. Tmavý režim není.

## Brána 1: spec

**Vzhled (jedna věta):** čistá bílá komiksová stránka. Obrazovka je složená z panelů s tenkou černou inkoustovou linkou a bílým gutterem, má jednu přímou barvu (oranžová z Torenova banneru) a řečovou bublinu jen tam, kde opravdu mluví Toren.

**Podpisový prvek:** **Pás premiéry**, komiksový strip ze čtyř malých panelů: *Tipy | Premiéra | 1. víkend | Čísla UFD*. Panel, ve kterém film právě je, je vybarvený přímou barvou. Hotové panely mají inkoustovou fajfku, budoucí jsou prázdné bílé. Strip se opakuje na Dnes, v detailu, v tipovačce i v kalendáři. Premiéra jako příběh, který se čte zleva doprava.

**Komiksové prvky a jejich práce v UI** (nic navíc):
| Prvek | Práce |
|---|---|
| Panely + gutter 10 pt | mřížka obrazovky, jeden panel = jeden úkol (premiéra, tip, video) |
| Inkoustová linka 1,5 pt `#111` | jediný způsob, jak oddělit plochy. Žádné stíny, žádné karty se stínem |
| Vyprávěcí box (caption) | **odpočet**: „Už za 1 den, 6 hodin a 59 minut…“ v přímé barvě, přečnívá přes horní hranu panelu premiéry |
| Řečová bublina | **jen** titulek Torenova videa (jeho vlastní slova z RSS), s ocáskem k náhledu. Ve fázi 2 i teorie |
| Malý caption dole v panelu | vedlejší fakt („Ve stejný den: Duna: Část třetí“) |

**Tokeny** (`Core/Theme.swift`, jen bílý režim, `UIUserInterfaceStyle = Light`):

| Token | Hodnota | Pozn. |
|---|---|---|
| page | `#FFFFFF` | stránka i panely, čistá bílá je tu záměr („clean“) |
| ink | `#111111` | text, linky panelů. 18,9 : 1 |
| muted | `#5E5E5E` | vedlejší text. 6,5 : 1 |
| tint | `#F4F4F2` | skeleton a prázdná místa uvnitř panelů |
| **spot** (přímá barva) | `#F28C1E` | jen výplň: vyprávěcí box, aktuální panel stripu, tlačítko tipu. Text na ní vždy ink (7,7 : 1) |
| alert | `#B3261E` | jen chyby (6,5 : 1) |

- **Písma:** *Big Shoulders Display* ExtraBold (názvy filmů, velká čísla). *Patrick Hand* (OFL) jen pro komiksové písmo ve vyprávěcích boxech, bublinách a popiscích stripu. *SF Pro* pro čtený text a ovládání (Dynamic Type). Žádný Comic Sans, Bangers ani Comic Neue.
- **Linky a rohy:** panely mají linku 1,5 pt a roh 4 pt (tištěný panel, ne karta). Bubliny jsou ovál s ocáskem.
- **Pohyb:** `snappy` (0,3 / 0,86) na stisk a změnu stavu, `smooth` (0,45 / 1,0) na příchod panelů po sobě (stagger 50 ms, jako čtení stránky). `.numericText()` u čísel. Reduce Motion: jen prolnutí.
- **Sklo:** jen nativní Liquid Glass iOS 26: tab bar, toolbar „Světy“ a `.glassProminent` tlačítko „Tipnout si“. Žádné vlastní rozmazání.

**Hierarchie obrazovky Dnes (stránka komiksu):**
1. **Velký panel premiéry**: vyprávěcí box s odpočtem, pod ním obří název filmu a datum v ČR se zdrojem. Největší plocha na stránce.
2. **Pás premiéry** (strip 4 panelů) hned pod ním a **panel tipovačky** s jediným barevným tlačítkem.
3. **Panel od Torena**: řečová bublina s titulkem jeho nejnovějšího videa z živého RSS, pod ní náhled.

**Stavy hera:**
- **empty**: ve zvolených světech není premiéra. Velký panel s vyprávěcím boxem „Mezitím ve tvých světech…“ a titulkem „Zatím nic nepremiéruje“, tlačítko „Přidat světy“, caption „Mezitím v kinech: Avengers: Doomsday · čt 17. 12.“. Strip a tip se neukazují.
- **loading**: panel videa má šedou bublinu a šedý náhled ve tvaru obsahu (skeleton).
- **error (RSS nedostupné)**: panel videa bez bubliny (nikdo nemluví), inkoustový text chyby, věta „premiéry a tipy fungují offline“ a „Zkusit znovu“.
- **typický**: jedna premiéra, otevřená tipovačka a „Ve stejný den“.
- **heavy**: dlouhé české titulky videí v bublině (max 3 řádky), velký Dynamic Type (`today-xl`).
- **tipped**: místo tlačítka „Tvůj tip: 64 mil. Kč“ a „Skutečnost: [placeholder]“.

## Brána 2: generic-baseline test

**Defaultní AI filmová appka by měla:**
- karusel plakátů přes celou šířku s tmavým přechodem a „Trending now“,
- navy nebo černou se zlatým či červeným akcentem a Inter všude,
- řady stejných karet s plakáty a hvězdičkami,
- odpočet jako čtyři svítící boxy DNY / HODINY / MINUTY / SEKUNDY.

**Defaultní AI „komiksová“ verze by měla:**
- Comic Sans nebo Bangers na všem včetně tlačítek a odstavců,
- výbuchy „POW!“ a „BAM!“ jako dekoraci bez obsahu,
- halftone tečky přes každé pozadí, panely natočené o pár stupňů,
- tlusté offsetové stíny (neo-brutalismus), červenou, žlutou a modrou najednou,
- bubliny s texty, které nikdo neřekl, a emoji.

**Moje verze se liší tím, že:**
1. **Panel = úkol.** Mřížka panelů je informační struktura obrazovky (premiéra, tip, video). Nejsou to dekorace přes obsah. Gutter nahrazuje karty a stíny.
2. **Odpočet je vyprávění.** Je to vyprávěcí box „Už za 1 den, 6 hodin…“ jako v komiksu, žádné čtyři boxy.
3. **Bublina jen pro skutečnou řeč.** Mluví jen Toren a jen svým skutečným titulkem z RSS. Když RSS spadne, bublina zmizí. Nikdo nemluví za něj.
4. **Pás premiéry jako strip.** Životní cyklus premiéry je nakreslený jako čtyři panely jdoucí po sobě. To je struktura, kterou má jen tahle appka.
5. **Jedna přímá barva a tenká linka.** Oranžová z Torenova banneru, žádná trojice primárních barev, halftone ani offset stínů. Komiksové písmo jen v boxech a bublinách, ostatní text je SF.
6. **Žádné plakáty.** Film je obří kondenzovaný titulek uvnitř panelu, protože nemáme práva ani TMDB klíč.

## Brána 3: pořadí stavby
Tokeny (`Theme.swift`) → komponenty (`Components.swift`: Panel, Caption, Bubble, Pás premiéry) → obrazovka (`TodayView.swift`).

## Demo režim (screenshoty ze simulátoru)
`-demo -screen <název>`: `today`, `tipped`, `empty`, `loading`, `error`, `scrolled`, plus `today` s `-UIPreferredContentSizeCategoryName UICTContentSizeCategoryAccessibilityL` (= `today-xl`).
V demu je čas pevně 15. 12. 2026 17:41 (Praha), aby odpočet na screenshotech seděl. RSS je i v demu živé, jen `loading` a `error` ho vynutí.

## Web (fáze 2, část B): rozšíření existujícího systému
Brána 1 pro web = **existující systém appky**, nic nového: stejné tokeny (`web/app/globals.css` jako CSS proměnné), stejná písma (lokální soubory přes `next/font/local`, žádné Google Fonts), panely s linkou 1,5 px, vyprávěcí box s odpočtem, pás premiéry, bublina jen u teorie.
- **Sdílecí stránka tipovačky** `/tip/[id]`: hlavní věc je tip (velké číslo, posuvník, jedno oranžové tlačítko). Na mobilu jde tip hned pod pás premiéry, teorie až pod něj.
- **Sdílecí stránka teorie** `/teorie/[id]`: bublina s teorií, věřím / nevěřím, po uzavření razítko PRAVDA / OMYL.
- **Studio** `/studio`: založit teorii, uzavřít ji, zadat tržby se zdrojem. Hlavní akce je založit teorii (oranžová), zadání tržeb je vedlejší, protože přichází až po víkendu.
- **Stavy:** loading = skeleton do načtení localStorage, chyba = inline u pole (`aria-invalid` + `role="alert"`), neznámá teorie = vlastní hláška, 404 = komiksový panel.
- **Generic-baseline web:** defaultní AI verze by byla landing page s hero gradientem, třemi kartami „Predict / Discuss / Win“ a dashboardem studia se 4 KPI kartami. Tady místo toho: jedna stránka = jeden úkol z popisku videa, Studio je formulář a seznam, žádné KPI, žádná čísla bez zdroje.
