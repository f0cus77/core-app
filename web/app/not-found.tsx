import Link from "next/link";
import { TopBar } from "@/components/TopBar";

export default function NotFound() {
  return (
    <main className="page">
      <TopBar />
      <section className="panel panel-flush">
        <span className="caption caption-spot">Mezitím na špatné adrese…</span>
        <div className="panel-body stack">
          <h1 className="display title-xl">Tahle stránka neexistuje</h1>
          <p>Odkaz je možná useknutý. Tipovačky a teorie najdeš na rozcestníku.</p>
          <Link href="/" className="btn btn-small btn-link">Na rozcestník</Link>
        </div>
      </section>
    </main>
  );
}
