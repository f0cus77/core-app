"use client";

import Link from "next/link";
import { type Theory, filmById, shortDay } from "@/lib/data";
import { update, useWebState } from "@/lib/local";

export function TheoryClient({ id, seed }: { id: string; seed: Theory | null }) {
  const state = useWebState();
  const theory = seed ?? state?.custom.find((t) => t.id === id) ?? null;

  if (!theory && state === null) {
    return <div className="panel stack" aria-busy="true"><div className="skeleton" style={{ height: "5rem" }} /><div className="skeleton" /></div>;
  }
  if (!theory) {
    return (
      <div className="panel stack">
        <h1 className="display title-l">Tahle teorie tu není</h1>
        <p>Možná ji Toren založil jen na jiném zařízení, nebo odkaz není celý.</p>
        <Link href="/" className="btn btn-small btn-link">Zpět na rozcestník</Link>
      </div>
    );
  }

  const film = filmById(theory.filmId);
  const vote = state?.votes[theory.id];
  const result = state?.resolutions[theory.id];
  const closed = result !== undefined;
  const isToren = Boolean(theory.torenVideo) || theory.custom;

  function setVote(believe: boolean) {
    if (closed) return;
    update((s) => ({ ...s, votes: { ...s.votes, [theory!.id]: believe } }));
  }

  return (
    <div className="grid grid-2">
      <section className="panel panel-flush">
        <span className="caption caption-spot">Věříš tomu? Po premiéře Toren řekne, kdo měl pravdu.</span>
        <div className="panel-body stack">
          <div>
            <p className="bubble">{theory.text}</p>
            <div className="speaker">
              {isToren ? "Toren" : <>Komunita <span className="tag-sample">ukázka</span></>}
              {closed ? <span className={`stamp${vote === result ? " is-hit" : ""}`} style={{ marginLeft: "auto" }}>{result ? "PRAVDA" : "OMYL"}</span> : null}
            </div>
          </div>
          {theory.torenVideo ? (
            <p className="small">
              z videa <a href={`https://www.youtube.com/watch?v=${theory.torenVideo.id}`} rel="noopener noreferrer" target="_blank">„{theory.torenVideo.title}“</a>
            </p>
          ) : null}
          <div className="choices" role="group" aria-label="Tvůj hlas">
            <button className="choice" aria-pressed={vote === true} disabled={closed || state === null} onClick={() => setVote(true)}>Věřím</button>
            <button className="choice" aria-pressed={vote === false} disabled={closed || state === null} onClick={() => setVote(false)}>Nevěřím</button>
          </div>
          <p className="small" aria-live="polite">
            {closed
              ? vote === undefined ? "Uzavřeno. Nehlasoval jsi." : vote === result ? "Trefa. V appce za to je odznak Věštec." : "Tentokrát vedle."
              : vote === undefined ? "Hlas se uloží jen v tomhle prohlížeči." : "Hlas uložen. Do premiéry ho můžeš změnit."}
          </p>
        </div>
      </section>
      {film ? (
        <aside className="panel stack">
          <span className="caps muted">Film</span>
          <h2 className="display title-l">{film.title}</h2>
          <p className="muted">{film.venue} · {shortDay(film.czRelease)} · zdroj {film.releaseSource}</p>
          {film.tip ? <Link href={`/tip/${film.id}`} className="btn btn-small btn-link">Tipnout si tržby</Link> : null}
          <p className="small muted">Komunitní teorie a hlasy ostatních jsou zatím ukázka. Torenovy teorie jsou [Torenova teorie], dokud je nezadá sám.</p>
        </aside>
      ) : null}
    </div>
  );
}
