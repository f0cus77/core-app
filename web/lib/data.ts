// Seed data webu – stejná jako v iOS appce (Core/SeedData.swift). Každý údaj má zdroj.
// Co zdroj nemá, je [placeholder]. Komunitní obsah je ukázka.

export type Film = {
  id: string;
  title: string;
  world: string;
  /** premiéra v ČR, ISO s časovou zónou Prahy */
  czRelease: string;
  venue: string;
  releaseSource: string;
  releaseSourceUrl: string;
  releaseNote?: string;
  tip?: {
    question: string;
    comparison: string;
    comparisonSource: string;
    comparisonSourceUrl: string;
    startMillions: number;
  };
};

export type Theory = {
  id: string;
  filmId: string;
  /** Torenovo skutečné video z RSS; bez něj jde o ukázku komunity */
  torenVideo?: { title: string; id: string };
  text: string;
  /** vytvořil Toren ve Studiu (jen v tomhle prohlížeči) */
  custom?: boolean;
};

export const films: Film[] = [
  {
    id: "avengers-doomsday",
    title: "Avengers: Doomsday",
    world: "MCU",
    czRelease: "2026-12-17T00:00:00+01:00",
    venue: "Kino ČR",
    releaseSource: "Forbes.cz",
    releaseSourceUrl: "https://forbes.cz/novi-avengers-jeste-nejsou-v-kinech-ale-uz-ted-maji-predprodeje-za-miliardu-korun/",
    tip: {
      question: "Kolik vydělá v Česku za první víkend?",
      comparison: "Endgame (2019) za první víkend: zhruba 58 mil. Kč",
      comparisonSource: "ČT24",
      comparisonSourceUrl: "https://ct24.ceskatelevize.cz/ekonomika/2800994",
      startMillions: 58,
    },
  },
  {
    id: "duna-3",
    title: "Duna: Část třetí",
    world: "Duna",
    czRelease: "2026-12-17T00:00:00+01:00",
    venue: "Kino ČR",
    releaseSource: "Deník.cz",
    releaseSourceUrl: "https://www.denik.cz/kultura/duna-3-trailer/",
    releaseNote: "datum v ČR zatím jen plánované",
  },
];

export const theories: Theory[] = [
  { id: "t-doom-toren-1", filmId: "avengers-doomsday", torenVideo: { title: "ROZBOR finálního traileru AVENGERS: DOOMSDAY!", id: "ohveCdTs51A" }, text: "[Torenova teorie]" },
  { id: "t-doom-toren-2", filmId: "avengers-doomsday", torenVideo: { title: "Rozpitvání DOOMSDAY traileru a Toren-Merch!", id: "KXcJox7cZSU" }, text: "[Torenova teorie]" },
  { id: "t-doom-sample-1", filmId: "avengers-doomsday", text: "Doom nebude hlavní padouch, jen loutka někoho dalšího." },
  { id: "t-doom-sample-2", filmId: "avengers-doomsday", text: "Ve scéně po titulcích se objeví postavy z jiného vesmíru." },
  { id: "t-duna-sample-1", filmId: "duna-3", text: "Film skončí jinak než kniha Spasitel Duny." },
];

export const filmById = (id: string) => films.find((f) => f.id === id);
export const theoryById = (id: string) => theories.find((t) => t.id === id);

const dayFmt = new Intl.DateTimeFormat("cs-CZ", { weekday: "short", day: "numeric", month: "numeric", timeZone: "Europe/Prague" });
export const shortDay = (iso: string) => dayFmt.format(new Date(iso));
export const millions = (n: number) => `${n.toLocaleString("cs-CZ")} mil.\u00a0Kč`;
