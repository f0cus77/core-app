import Link from "next/link";
import { films, theories, shortDay } from "@/lib/data";
import { TopBar } from "@/components/TopBar";

// Rozcestník lokálního dema: sdílecí stránky (dává je Toren do popisku videa) a Studio.
export default function Home() {
  const tipFilms = films.filter((f) => f.tip);
  return (
    <main className="page">
      <TopBar />
      <div className="grid grid-2">
        <section className="panel panel-flush">
          <span className="caption caption-spot">Premiéra jako událost…</span>
          <div className="panel-body stack">
            <h1 className="display title-xl">Tipni, odpočítávej, po kině zjisti, jestli jsi měl pravdu.</h1>
            <p className="muted">Tyhle stránky dává Toren do popisku videa. Fungují i bez appky.</p>
          </div>
        </section>
        <section className="stack">
          <div className="panel stack">
            <h2 className="caps">Tipovačky</h2>
            {tipFilms.map((f) => (
              <Link key={f.id} href={`/tip/${f.id}`} className="row">
                <span>{f.title}</span><span className="muted small">{shortDay(f.czRelease)}</span>
              </Link>
            ))}
          </div>
          <div className="panel stack">
            <h2 className="caps">Teorie</h2>
            {theories.map((t) => (
              <Link key={t.id} href={`/teorie/${t.id}`} className="row">
                <span>{t.torenVideo ? `Teorie z videa „${t.torenVideo.title}“` : t.text}</span>
                <span className="muted small">{t.torenVideo ? "Toren" : "ukázka"}</span>
              </Link>
            ))}
          </div>
          <Link href="/studio" className="btn btn-primary btn-link" style={{ justifySelf: "stretch" }}>
            Otevřít Studio pro Torena
          </Link>
        </section>
      </div>
    </main>
  );
}
