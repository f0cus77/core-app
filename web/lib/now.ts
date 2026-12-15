"use client";

import { useSyncExternalStore } from "react";

/** Aktuální čas zaokrouhlený na `ms`. Na serveru a před hydratací null (bez nesouladu HTML). */
export function useNow(ms: number): number | null {
  return useSyncExternalStore(
    (onChange) => {
      const id = window.setInterval(onChange, ms);
      return () => window.clearInterval(id);
    },
    () => Math.floor(Date.now() / ms) * ms,
    () => null,
  );
}
