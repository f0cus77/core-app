import type { Metadata } from "next";
import localFont from "next/font/local";
import "./globals.css";

// Písma jsou lokální soubory (OFL) – nic se nestahuje z Google Fonts.
const display = localFont({ src: "./fonts/BigShouldersDisplay-ExtraBold.ttf", variable: "--font-display", weight: "800", display: "swap" });
const letter = localFont({ src: "./fonts/PatrickHand-Regular.ttf", variable: "--font-letter", weight: "400", display: "swap" });

export const metadata: Metadata = {
  title: "Core – premiéra jako událost",
  description: "Tipni si tržby, hlasuj o teoriích a po kině zjisti, jestli jsi měl pravdu. Neoficiální demo kolem kanálu Toren.",
  robots: { index: false, follow: false },
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="cs" className={`${display.variable} ${letter.variable}`}>
      <body>{children}</body>
    </html>
  );
}
