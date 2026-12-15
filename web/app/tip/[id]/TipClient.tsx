"use client";

import Link from "next/link";
import { useRef, useState } from "react";
import { useNow } from "@/lib/now";
import { type Film, millions, shortDay, theories } from "@/lib/data";
import { update, useWebState } from "@/lib/local";
import { Countdown } from "@/components/Countdown";
import { Strip, phase } from "@/components/Strip";

export function TipClient({ film }: { film: Film }) {
  const tip = film.tip!;
  const state = useWebState();
  const now = useNow(60000);
  const [value, setValue] = useState(tip.startMillions);
  const [editing, setEditing] = useState(false);
  const changeRef = useRef<HTMLButtonElement>(null);

  const mine = state?.tips[film.id];
  const actual = state?.actuals[film.id];
  const closed = now !== null && now >= new Date(film.czRelease).getTime();
  const showForm = state !== null && !closed && (mine === undefined || editing);

  function save() {
    update((s) => ({ ...s, tips: { ...s.tips, [film.id]: value } }));
    setEditing(false);
    // Tlačítko zmizí s formulářem – fokus přesunout na „Změnit“, ať klávesnice nespadne na začátek stránky.
    window.requestAnimationFrame(() => changeRef.current?.focus());
  }

  return (
    <div className="grid grid-2">
      <section className="stack">
        <div className="panel panel-flush">
          <span className="caption caption-spot"><Countdown release={film.czRelease} /></span>
          <div className="panel-body stack">
            <h1 className="display title-xl">{film.title}</h1>
            <p className="muted">
              {film.world} · {film.venue} · {shortDay(film.czRelease)} ·{" "}
              zdroj <a href={film.releaseSourceUrl} rel="noopener noreferrer" target="_blank">{film.releaseSource}</a>
            </p>
          </div>
        </div>
        <Strip release={film.czRelease} current={now === null ? 0 : phase(film.czRelease, now)} hasActual={Boolean(actual)} />
      </section>

      <section className="panel stack" aria-labelledby="tip-q">
        <div className="hstack" style={{ justifyContent: "space-between" }}>
          <span className="caps">Tipovačka</span>
          <span className="small muted">{closed ? "tipy uzavřené" : "zavírá se při premiéře"}</span>
        </div>
        <h2 id="tip-q" style={{ fontSize: "1.4rem" }}>{tip.question}</h2>
        <p className="small muted">
          {tip.comparison} · zdroj <a href={tip.comparisonSourceUrl} rel="noopener noreferrer" target="_blank">{tip.comparisonSource}</a>
        </p>

        {state === null ? (
          <div className="stack" aria-busy="true" aria-label="Načítám tvůj tip">
            <div className="skeleton" style={{ height: "4rem", width: "60%" }} />
            <div className="skeleton" style={{ height: "3rem" }} />
          </div>
        ) : showForm ? (
          <div className="stack">
            <label htmlFor="tip-range" className="small">Tvůj tip v milionech korun</label>
            <output htmlFor="tip-range" className="big-number">{millions(value)}</output>
            <input id="tip-range" className="range" type="range" min={5} max={150} step={1} value={value}
              onChange={(e) => setValue(Number(e.target.value))} aria-valuetext={millions(value)} />
            <button className="btn btn-primary" onClick={save}>{mine === undefined ? "Tipnout si" : "Uložit změnu"}</button>
            <p className="small muted">Tip se uloží jen v tomhle prohlížeči. V appce Core se pak počítá do žebříčku.</p>
          </div>
        ) : (
          <div className="stack">
            <span className="caps muted">Tvůj tip</span>
            <p className="big-number">{mine !== undefined ? millions(mine) : "—"}</p>
            {!closed && mine !== undefined ? <button ref={changeRef} className="btn btn-small" onClick={() => { setValue(mine); setEditing(true); }}>Změnit</button> : null}
          </div>
        )}

        <div className="rows">
          <div className="row"><span className="muted">Skutečnost podle UFD</span><b>{actual ? millions(actual.millions) : "[placeholder]"}</b></div>
          <div className="row"><span className="muted">Tvoje odchylka</span><b>{actual && mine !== undefined ? diff(mine, actual.millions) : "[placeholder]"}</b></div>
        </div>
        {actual ? <p className="small muted">Zadáno ve Studiu · zdroj {actual.source}</p> : <p className="small muted">UFD zveřejňuje tržby po víkendu.</p>}
        <p className="small">Celá tipovačka, žebříček a spoilery po kině: appka Core <span className="muted">[odkaz do App Store – placeholder]</span></p>
      </section>
        <div className="panel stack full-row">
          <h2 className="caps">Teorie k filmu</h2>
          {theories.filter((t) => t.filmId === film.id).map((t) => (
            <Link key={t.id} href={`/teorie/${t.id}`} className="row">
              <span>{t.torenVideo ? `Teorie z videa „${t.torenVideo.title}“` : t.text}</span>
              <span className="muted small">{t.torenVideo ? "Toren" : "ukázka"}</span>
            </Link>
          ))}
        </div>
    </div>
  );
}

function diff(tip: number, actual: number) {
  const d = tip - actual;
  return d === 0 ? "přesně" : `${d > 0 ? "+" : "−"}${millions(Math.abs(d))}`;
}
