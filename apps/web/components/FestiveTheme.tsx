'use client';

import { useEffect, useState } from 'react';
import { usePathname } from 'next/navigation';
import './festive.css';

type Season = { name: 'christmas' | 'newyear'; year: number } | null;

/** Christmas: 1–25 Dec. New Year: 26 Dec – 5 Jan. India time. */
function seasonFor(date: Date): Season {
  const [year, month, day] = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata' })
    .format(date)
    .split('-')
    .map(Number);
  if (month === 12) return { name: day <= 25 ? 'christmas' : 'newyear', year: year + 1 };
  if (month === 1 && day <= 5) return { name: 'newyear', year };
  return null;
}

export function useSeason(): Season {
  const pathname = usePathname() || '';
  const [season, setSeason] = useState<Season>(() => seasonFor(new Date()));
  useEffect(() => {
    // ?festive=christmas | newyear previews a season on any date.
    const preview = new URLSearchParams(window.location.search).get('festive');
    setSeason(
      preview === 'christmas' || preview === 'newyear'
        ? { name: preview, year: seasonFor(new Date())?.year ?? new Date().getFullYear() + 1 }
        : seasonFor(new Date()),
    );
  }, [pathname]);
  return pathname.startsWith('/cabs/partner') ? null : season;
}

/** Marks the page so the header can wear its string of lights. */
export function FestiveTheme() {
  const season = useSeason();
  useEffect(() => {
    if (!season) return;
    document.documentElement.dataset.season = season.name;
    return () => {
      delete document.documentElement.dataset.season;
    };
  }, [season?.name]);
  return null;
}
