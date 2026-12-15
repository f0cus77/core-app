"use client";

import { useNow } from "@/lib/now";

const plural = (n: number, one: string, few: string, many: string) => (n === 1 ? one : n >= 2 && n <= 4 ? few : many);

/** Odpočet jako komiksové vyprávění: „Už za 1 den, 6 hodin a 19 minut…“ */
export function Countdown({ release }: { release: string }) {
  const now = useNow(1000);

  if (now === null) return <p className="countdown" aria-busy="true">Už za <span className="skeleton-inline" />…</p>;

  const s = Math.max(0, Math.floor((new Date(release).getTime() - now) / 1000));
  if (s === 0) return <p className="countdown">Už je v kinech.</p>;
  const d = Math.floor(s / 86400), h = Math.floor((s % 86400) / 3600), m = Math.floor((s % 3600) / 60), sec = s % 60;
  const parts: [number, string][] = d > 0
    ? [[d, plural(d, "den", "dny", "dní")], [h, plural(h, "hodinu", "hodiny", "hodin")], [m, plural(m, "minutu", "minuty", "minut")]]
    : [[h, plural(h, "hodinu", "hodiny", "hodin")], [m, plural(m, "minutu", "minuty", "minut")], [sec, plural(sec, "sekundu", "sekundy", "sekund")]];

  return (
    <p className="countdown" aria-live="off">
      Už za <b>{parts[0][0]}</b> {parts[0][1]}, <b>{parts[1][0]}</b> {parts[1][1]} a <b>{parts[2][0]}</b> {parts[2][1]}…
    </p>
  );
}
