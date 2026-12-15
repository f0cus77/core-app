import Link from "next/link";

export function TopBar({ right }: { right?: React.ReactNode }) {
  return (
    <header className="topbar">
      <Link href="/" className="brand">CORE</Link>
      <span className="small muted">{right ?? "neoficiální demo kolem kanálu Toren"}</span>
    </header>
  );
}
