import type { Metadata } from "next";
import { theories, theoryById } from "@/lib/data";
import { TopBar } from "@/components/TopBar";
import { TheoryClient } from "./TheoryClient";

export function generateStaticParams() {
  return theories.map((t) => ({ id: t.id }));
}

export async function generateMetadata({ params }: PageProps<"/teorie/[id]">): Promise<Metadata> {
  const { id } = await params;
  const t = theoryById(id);
  return { title: t?.torenVideo ? `Teorie z videa „${t.torenVideo.title}“ – Core` : "Teorie – Core" };
}

export default async function TheoryPage({ params }: PageProps<"/teorie/[id]">) {
  const { id } = await params;
  // Teorie založené ve Studiu žijí zatím jen v prohlížeči → dohledá je klient.
  return (
    <main className="page">
      <TopBar right="teorie · věříš, nebo ne?" />
      <TheoryClient id={id} seed={theoryById(id) ?? null} />
    </main>
  );
}
