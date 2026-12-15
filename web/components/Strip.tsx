import { shortDay } from "@/lib/data";

/** Pás premiéry: Tipy | Premiéra | 1. víkend | Čísla UFD. Aktuální panel v přímé barvě. */
export function Strip({ release, current, hasActual }: { release: string; current: number; hasActual: boolean }) {
  const r = new Date(release);
  const before = new Date(r.getTime() - 1000);
  const weekendEnd = new Date(r.getTime() + 3 * 86400000);
  const dm = new Intl.DateTimeFormat("cs-CZ", { day: "numeric", month: "numeric", timeZone: "Europe/Prague" });
  const d = new Intl.DateTimeFormat("cs-CZ", { day: "numeric", timeZone: "Europe/Prague" });
  const stops = [
    ["Tipy", `do ${dm.format(before)}`],
    ["Premiéra", shortDay(release)],
    ["1. víkend", `${d.format(r)}–${dm.format(weekendEnd)}`],
    ["Čísla UFD", hasActual ? "venku" : "po víkendu"],
  ];
  return (
    <ol className="strip" aria-label={`Pás premiéry, teď: ${stops[current][0]}`}>
      {stops.map(([name, detail], i) => (
        <li key={name} className={i === current ? "is-now" : i < current ? "is-done" : "is-next"}>
          <span className="strip-name">{name}{i < current ? " ✓" : ""}</span>
          <span className="strip-detail">{detail}</span>
        </li>
      ))}
    </ol>
  );
}

/** Ve které fázi je film podle času. */
export function phase(release: string, now: number): number {
  const r = new Date(release).getTime();
  if (now < r) return 0;
  if (now < r + 86400000) return 1;
  if (now < r + 4 * 86400000) return 2;
  return 3;
}
