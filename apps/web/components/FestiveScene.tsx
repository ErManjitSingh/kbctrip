'use client';

import { Berkshire_Swash } from 'next/font/google';
import { useSeason } from '@/components/FestiveTheme';
import './festive.css';

const script = Berkshire_Swash({ subsets: ['latin'], weight: '400', display: 'swap' });

const SNOW = Array.from({ length: 46 }, (_, i) => ({
  left: `${(i * 37 + 11) % 100}%`,
  size: 2 + (i % 4),
  duration: 7 + (i % 6) * 1.6,
  delay: -((i * 17) % 23) / 2,
}));

const BURSTS = [
  { x: '9%', y: '30%', c: '#ffd45c', d: 0 },
  { x: '88%', y: '24%', c: '#ff7aa8', d: 0.9 },
  { x: '78%', y: '52%', c: '#7fd4ff', d: 1.7 },
  { x: '21%', y: '14%', c: '#9dffb0', d: 2.4 },
];

const BANNER_PINES = [[52, 122], [112, 86], [160, 60], [1040, 66], [1096, 100], [1156, 134]];
/* The card crops the sides of the landscape, so its trees sit nearer the middle. */
const CARD_PINES = [[410, 104], [458, 70], [748, 74], [796, 112]];

function Pine({ x, h }: { x: number; h: number }) {
  const w = h * 0.62;
  return (
    <g transform={`translate(${x} ${160 - h})`}>
      <path
        d={`M0 0L${w * 0.28} ${h * 0.3}H${w * 0.14}L${w * 0.4} ${h * 0.62}H${w * 0.24}L${w / 2} ${h}H${-w / 2}L${-w * 0.24} ${h * 0.62}H${-w * 0.4}L${-w * 0.14} ${h * 0.3}H${-w * 0.28}Z`}
        fill="#06251f"
      />
      <path d={`M0 0L${w * 0.28} ${h * 0.3}Q0 ${h * 0.22} ${-w * 0.28} ${h * 0.3}Z`} fill="#eaf4ff" />
      {[[-0.12, 0.27], [0.18, 0.55], [-0.24, 0.58], [0.04, 0.82], [-0.3, 0.92], [0.32, 0.9]].map(([a, b], i) => (
        <circle key={i} className="fx-bulb" cx={a * w} cy={b * h} r="2.6" fill={['#ffd45c', '#ff5d6c', '#7fd4ff'][i % 3]} style={{ animationDelay: `${i * 0.35}s` }} />
      ))}
    </g>
  );
}

/** The seasonal scene that takes over the home banner. */
export function FestiveScene({ variant }: { variant: 'banner' | 'card' }) {
  const season = useSeason();
  if (!season) return null;
  const christmas = season.name === 'christmas';

  return (
    <div className={`fx fx-${variant} fx-${season.name}`}>
      <div className="fx-sky" aria-hidden="true">
        {christmas ? (
          <>
            <span className="fx-moon" />
            {SNOW.map((f, i) => (
              <i key={i} className="fx-snow" style={{ left: f.left, width: f.size, height: f.size, animationDuration: `${f.duration}s`, animationDelay: `${f.delay}s` }} />
            ))}
          </>
        ) : (
          <>
            <span className="fx-year">{season.year}</span>
            {BURSTS.map((b, i) => (
              <span key={i} className="fx-burst" style={{ left: b.x, top: b.y, color: b.c }}>
                {Array.from({ length: 14 }, (_, k) => (
                  <b key={k} style={{ transform: `rotate(${(k * 360) / 14}deg)` }}>
                    <em style={{ animationDelay: `${b.d}s` }} />
                  </b>
                ))}
              </span>
            ))}
          </>
        )}
        <svg className="fx-land" viewBox="0 0 1200 160" preserveAspectRatio="xMidYMax slice">
          <path d="M0 118L150 62L262 104L410 40L560 112L700 70L860 120L1010 48L1200 108V160H0Z" fill="#9fc0ee" opacity=".35" />
          <path d="M0 140C180 112 300 150 470 134S800 112 940 138S1110 142 1200 124V160H0Z" fill="#eaf4ff" />
          {(variant === 'card' ? CARD_PINES : BANNER_PINES).map(([x, h]) => (
            <Pine key={x} x={x} h={h} />
          ))}
        </svg>
      </div>
      <div className="fx-words">
        <p className={`fx-greet ${script.className}`}>{christmas ? 'Merry Christmas' : 'Happy New Year'}</p>
        <p className="fx-line">
          {christmas ? 'Snow in Manali or sun in Goa? Pick your holiday.' : `Where will ${season.year} take you first?`}
        </p>
      </div>
    </div>
  );
}
