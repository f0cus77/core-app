import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { films, filmById } from "@/lib/data";
import { TopBar } from "@/components/TopBar";
import { TipClient } from "./TipClient";

export function generateStaticParams() {
  return films.filter((f) => f.tip).map((f) => ({ id: f.id }));
}

export async function generateMetadata({ params }: PageProps<"/tip/[id]">): Promise<Metadata> {
  const { id } = await params;
  const film = filmById(id);
  return { title: film ? `Tipni si: ${film.title} – Core` : "Tipovačka – Core" };
}

export default async function TipPage({ params }: PageProps<"/tip/[id]">) {
  const { id } = await params;
  const film = filmById(id);
  if (!film?.tip) notFound();
  return (
    <main className="page">
      <TopBar right="tipovačka · funguje i bez appky" />
      <TipClient film={film} />
    </main>
  );
}
