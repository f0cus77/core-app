"use client";

import Link from "next/link";
import { useState } from "react";
import { type Theory, films, millions, shortDay, theories as seedTheories } from "@/lib/data";
import { update, useWebState } from "@/lib/local";

/** Panel pro Torena: založit teorii, uzavřít ji po premiéře, zadat skutečné tržby. */
export function Studio() {
  const state = useWebState();

  if (state === null) {
    return (
      <div className="grid grid-2" aria-busy="true" aria-label="Načítám Studio">
        <div className="panel stack"><div className="skeleton" style={{ height: "2rem", width: "50%" }} /><div className="skeleton" style={{ height: "6rem" }} /></div>
        <div className="panel stack"><div className="skeleton" style={{ height: "2rem", width: "40%" }} /><div className="skeleton" style={{ height: "4rem" }} /></div>
      </div>
    );
  }

  const all: Theory[] = [...state.custom, ...seedTheories];
  const open = all.filter((t) => state.resolutions[t.id] === undefined).length;

  return (
    <div className="stack">
      <section className="panel panel-flush">
        <span className="caption caption-spot">Tvoje práce na týden: pár teorií, po premiéře je uzavřít, zadat tržby.</span>
        <div className="panel-body hstack" style={{ justifyContent: "space-between" }}>
          <h1 className="display title-l">Studio</h1>
          <p className="small muted">otevřené teorie: {open} · odhad práce: do hodiny týdně (odhad, neměřeno)</p>
        </div>
      </section>

      <div className="grid grid-2">
        <section className="stack">
          <NewTheory />
          <div className="panel stack">
            <h2 className="caps">Teorie</h2>
            {state.custom.length === 0 ? (
              <p className="small muted">Vlastní teorii jsi zatím nezaložil. Níž jsou teorie z dema: tvoje dvě s odkazem na video a dvě ukázkové od komunity.</p>
            ) : null}
            {all.map((t) => <TheoryRow key={t.id} theory={t} result={state.resolutions[t.id]} />)}
          </div>
        </section>
        <section className="stack">
          {films.filter((f) => f.tip).map((f) => <Actuals key={f.id} filmId={f.id} />)}
          <div className="panel stack">
            <h2 className="caps">Co vidí fanoušci</h2>
            <p className="small">Každá teorie a tipovačka má sdílecí stránku do popisku videa. Funguje i bez appky.</p>
            {films.filter((f) => f.tip).map((f) => (
              <Link key={f.id} href={`/tip/${f.id}`} className="row"><span>Tipovačka: {f.title}</span><span className="small muted">/tip/{f.id}</span></Link>
            ))}
          </div>
        </section>
      </div>
    </div>
  );
}

function NewTheory() {
  const [filmId, setFilmId] = useState(films[0].id);
  const [text, setText] = useState("");
  const [video, setVideo] = useState("");
  const [error, setError] = useState<{ text?: string; video?: string } | null>(null);
  const [done, setDone] = useState<string | null>(null);

  function submit(e: React.FormEvent) {
    e.preventDefault();
    const clean = text.trim();
    const errs: { text?: string; video?: string } = {};
    if (clean.length < 10) errs.text = "Napiš teorii aspoň jednou větou (10 znaků a víc).";
    const id = parseVideoId(video);
    if (video.trim() && !id) errs.video = "Tohle nevypadá jako odkaz na YouTube video.";
    if (errs.text || errs.video) { setError(errs); return; }
    const theory: Theory = {
      id: `t-custom-${Date.now().toString(36)}`,
      filmId,
      text: clean,
      custom: true,
      ...(id ? { torenVideo: { title: "tvoje video", id } } : {}),
    };
    update((s) => ({ ...s, custom: [theory, ...s.custom] }));
    setText(""); setVideo(""); setError(null); setDone(theory.id);
  }

  return (
    <form className="panel stack" onSubmit={submit} noValidate>
      <h2 className="caps">Nová teorie</h2>
      <div className="field">
        <label htmlFor="nt-film">Film</label>
        <select id="nt-film" className="input" value={filmId} onChange={(e) => setFilmId(e.target.value)}>
          {films.map((f) => <option key={f.id} value={f.id}>{f.title} · {shortDay(f.czRelease)}</option>)}
        </select>
      </div>
      <div className="field">
        <label htmlFor="nt-text">Teorie</label>
        <textarea id="nt-text" className="input" value={text} onChange={(e) => setText(e.target.value)}
          aria-invalid={Boolean(error?.text)} aria-describedby={error?.text ? "nt-text-err" : undefined}
          placeholder="Jedna věta, ve kterou fanoušci buď věří, nebo ne." />
        {error?.text ? <p id="nt-text-err" className="error" role="alert">{error.text}</p> : null}
      </div>
      <div className="field">
        <label htmlFor="nt-video">Odkaz na video (nepovinné)</label>
        <input id="nt-video" className="input" type="url" inputMode="url" value={video} onChange={(e) => setVideo(e.target.value)}
          aria-invalid={Boolean(error?.video)} aria-describedby={error?.video ? "nt-video-err" : undefined}
          placeholder="https://www.youtube.com/watch?v=…" />
        {error?.video ? <p id="nt-video-err" className="error" role="alert">{error.video}</p> : null}
      </div>
      <button className="btn btn-primary" type="submit">Založit teorii</button>
      {done ? <p className="small" aria-live="polite">Založeno. Sdílecí stránka: <Link href={`/teorie/${done}`}>/teorie/{done}</Link></p> : null}
    </form>
  );
}

function TheoryRow({ theory, result }: { theory: Theory; result: boolean | undefined }) {
  const label = theory.custom ? "tvoje" : theory.torenVideo ? "tvoje · z videa" : "ukázka komunity";
  const set = (value: boolean | undefined) =>
    update((s) => {
      const resolutions = { ...s.resolutions };
      if (value === undefined) delete resolutions[theory.id]; else resolutions[theory.id] = value;
      return { ...s, resolutions };
    });

  return (
    <div className="stack" style={{ borderTop: "1px solid rgba(17,17,17,.12)", paddingTop: 10 }}>
      <div className="hstack" style={{ justifyContent: "space-between", alignItems: "baseline" }}>
        <Link href={`/teorie/${theory.id}`} className="letter" style={{ fontSize: "1.15rem" }}>
          {theory.torenVideo && !theory.custom ? `${theory.text} – z videa „${theory.torenVideo.title}“` : theory.text}
        </Link>
        {result !== undefined ? <span className="stamp">{result ? "PRAVDA" : "OMYL"}</span> : null}
      </div>
      <div className="hstack">
        <span className="small muted">{label}</span>
        {result === undefined ? (
          <>
            <button className="btn btn-small" onClick={() => set(true)}>Uzavřít: pravda</button>
            <button className="btn btn-small" onClick={() => set(false)}>Uzavřít: omyl</button>
          </>
        ) : (
          <button className="btn btn-small" onClick={() => set(undefined)}>Znovu otevřít</button>
        )}
      </div>
    </div>
  );
}

function Actuals({ filmId }: { filmId: string }) {
  const state = useWebState();
  const film = films.find((f) => f.id === filmId)!;
  const saved = state?.actuals[filmId];
  const [value, setValue] = useState(saved ? String(saved.millions) : "");
  const [source, setSource] = useState(saved?.source ?? "UFD");
  const [error, setError] = useState<string | null>(null);

  function submit(e: React.FormEvent) {
    e.preventDefault();
    const n = Number(value.replace(",", "."));
    if (!value.trim() || !Number.isFinite(n) || n <= 0 || n > 1000) { setError("Zadej tržby v milionech Kč, číslo mezi 0 a 1000."); return; }
    if (!source.trim()) { setError("Bez zdroje to nepůjde ven. Napiš, odkud číslo je (např. UFD)."); return; }
    update((s) => ({ ...s, actuals: { ...s.actuals, [filmId]: { millions: Math.round(n * 10) / 10, source: source.trim(), enteredAt: new Date().toISOString() } } }));
    setError(null);
  }

  return (
    <form className="panel stack" onSubmit={submit} noValidate>
      <h2 className="caps">Skutečné tržby · {film.title}</h2>
      <p className="small muted">Zadej až po zveřejnění čísel UFD za první víkend. Pak se fanouškům vyhodnotí tipy.</p>
      <div className="hstack" style={{ alignItems: "end" }}>
        <div className="field" style={{ flex: "1 1 140px" }}>
          <label htmlFor={`act-${filmId}`}>Tržby (mil. Kč)</label>
          <input id={`act-${filmId}`} className="input" inputMode="decimal" value={value} onChange={(e) => setValue(e.target.value)}
            aria-invalid={Boolean(error)} aria-describedby={error ? `act-err-${filmId}` : undefined} placeholder="[placeholder]" />
        </div>
        <div className="field" style={{ flex: "1 1 140px" }}>
          <label htmlFor={`src-${filmId}`}>Zdroj</label>
          <input id={`src-${filmId}`} className="input" value={source} onChange={(e) => setSource(e.target.value)} />
        </div>
      </div>
      {error ? <p id={`act-err-${filmId}`} className="error" role="alert">{error}</p> : null}
      <button className="btn" type="submit">{saved ? "Opravit tržby" : "Zveřejnit tržby"}</button>
      <p className="small" aria-live="polite">
        {saved ? <>Zveřejněno: <b>{millions(saved.millions)}</b> · zdroj {saved.source}</> : "Zatím nezveřejněno."}
      </p>
    </form>
  );
}

function parseVideoId(input: string): string | null {
  const s = input.trim();
  if (!s) return null;
  const m = s.match(/(?:youtu\.be\/|v=|shorts\/)([A-Za-z0-9_-]{11})/);
  return m ? m[1] : null;
}
