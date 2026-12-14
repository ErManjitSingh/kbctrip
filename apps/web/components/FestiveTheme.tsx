'use client';

import { useEffect, useState, type CSSProperties } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import './festive.css';

type Season = 'christmas' | 'newyear';

/** Christmas: 1–25 Dec. New Year: 26 Dec – 5 Jan. India time. */
function seasonFor(date: Date): { season: Season; year: number } | null {
  const [year, month, day] = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata' })
    .format(date)
    .split('-')
    .map(Number);
  if (month === 12 && day <= 25) return { season: 'christmas', year: year + 1 };
  if (month === 12) return { season: 'newyear', year: year + 1 };
  if (month === 1 && day <= 5) return { season: 'newyear', year };
  return null;
}

const FLAKES = Array.from({ length: 24 }, (_, i) => ({
  left: `${(i * 41 + 7) % 100}%`,
  size: 3 + (i % 4),
  duration: 11 + (i % 7) * 2,
  delay: -((i * 13) % 19),
}));

export function FestiveTheme() {
  const pathname = usePathname() || '';
  const [state, setState] = useState<ReturnType<typeof seasonFor>>(null);

  useEffect(() => {
    // ?festive=christmas | newyear previews a season on any date.
    const preview = new URLSearchParams(window.location.search).get('festive');
    setState(
      preview === 'christmas' || preview === 'newyear'
        ? { season: preview, year: seasonFor(new Date())?.year ?? new Date().getFullYear() + 1 }
        : seasonFor(new Date()),
    );
  }, [pathname]);

  if (!state || pathname.startsWith('/cabs/partner')) return null;
  const christmas = state.season === 'christmas';

  return (
    <div className={`festive festive-${state.season}`}>
      <div className="festive-strip">
        <p>
          <span aria-hidden="true">{christmas ? '🎄' : '🎉'}</span>{' '}
          <strong>{christmas ? 'Merry Christmas' : `Happy New Year ${state.year}`}</strong>
          <span className="festive-sub">{christmas ? ' from KBC Trip.' : ' from all of us at KBC Trip.'}</span>
        </p>
        <Link href="/packages">{christmas ? 'Plan a holiday trip' : 'Plan your first trip of the year'}</Link>
      </div>
      <div className="festive-lights" aria-hidden="true">
        {Array.from({ length: 48 }, (_, i) => (
          <i key={i} />
        ))}
      </div>
      <div className="festive-fall" aria-hidden="true">
        {FLAKES.map((flake, i) => (
          <i
            key={i}
            style={{
              left: flake.left,
              width: flake.size,
              height: christmas ? flake.size : flake.size * 2,
              animationDuration: `${flake.duration}s`,
              animationDelay: `${flake.delay}s`,
            } as CSSProperties}
          />
        ))}
      </div>
    </div>
  );
}
