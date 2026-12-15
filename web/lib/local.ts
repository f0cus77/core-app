"use client";

// Lokální stav webu (localStorage). Nic se neodesílá – Supabase až po schválení.
import { useSyncExternalStore } from "react";
import type { Theory } from "./data";

export type WebState = {
  v: 1;
  /** id filmu → tip návštěvníka v mil. Kč */
  tips: Record<string, number>;
  /** id teorie → true věřím / false nevěřím */
  votes: Record<string, boolean>;
  /** id teorie → true pravda / false omyl (uzavírá Toren ve Studiu) */
  resolutions: Record<string, boolean>;
  /** teorie založené ve Studiu */
  custom: Theory[];
  /** id filmu → skutečné tržby zadané ve Studiu */
  actuals: Record<string, { millions: number; source: string; enteredAt: string }>;
};

const KEY = "core.web.v1";
const EMPTY: WebState = { v: 1, tips: {}, votes: {}, resolutions: {}, custom: [], actuals: {} };

let cache: WebState | null = null;
const listeners = new Set<() => void>();

function read(): WebState {
  if (cache) return cache;
  try {
    const raw = window.localStorage.getItem(KEY);
    const parsed = raw ? (JSON.parse(raw) as WebState) : null;
    cache = parsed && parsed.v === 1 ? { ...EMPTY, ...parsed } : EMPTY;
  } catch {
    cache = EMPTY;
  }
  return cache;
}

export function update(fn: (s: WebState) => WebState) {
  cache = fn(read());
  try {
    window.localStorage.setItem(KEY, JSON.stringify(cache));
  } catch {
    // plný nebo zakázaný localStorage: stav vydrží aspoň do zavření stránky
  }
  listeners.forEach((l) => l());
}

function subscribe(l: () => void) {
  listeners.add(l);
  const onStorage = (e: StorageEvent) => {
    if (e.key === KEY) {
      cache = null;
      l();
    }
  };
  window.addEventListener("storage", onStorage);
  return () => {
    listeners.delete(l);
    window.removeEventListener("storage", onStorage);
  };
}

/** null na serveru a před hydratací → komponenty ukážou skeleton. */
export function useWebState(): WebState | null {
  return useSyncExternalStore(subscribe, read, () => null);
}
