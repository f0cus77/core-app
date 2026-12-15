import type { Metadata } from "next";
import { TopBar } from "@/components/TopBar";
import { Studio } from "./Studio";

export const metadata: Metadata = { title: "Studio – Core" };

export default function StudioPage() {
  return (
    <main className="page">
      <TopBar right="Studio · lokální demo, nic se neodesílá" />
      <Studio />
    </main>
  );
}
