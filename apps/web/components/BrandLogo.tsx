'use client';

import Link from 'next/link';

type BrandLogoProps = {
  href?: string;
  className?: string;
  size?: 'sm' | 'md' | 'lg';
  tone?: 'ink' | 'light';
  wordmark?: boolean;
};

const sizes = {
  sm: { box: 28, type: 15.5, gap: 10 },
  md: { box: 34, type: 18, gap: 11 },
  lg: { box: 42, type: 22, gap: 12 },
} as const;

/** Pin-K mark: blue plate, white location pin with a K, ground shadow. Footer inverts plate. */
function LogoMark({ tone }: { tone: 'ink' | 'light' }) {
  const plate = tone === 'light' ? '#ffffff' : '#0745d9';
  const pin = tone === 'light' ? '#0745d9' : '#ffffff';
  const letter = tone === 'light' ? '#ffffff' : '#0745d9';
  const shadow = tone === 'light' ? '#0745d9' : '#ffffff';

  return (
    <svg viewBox="0 0 100 100" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden>
      <rect width="100" height="100" rx="28" fill={plate} />
      <ellipse cx="50" cy="80" rx="21" ry="5.5" fill={shadow} opacity="0.45" />
      <path d="M50 14c-14 0-25 11-25 25 0 18 25 38 25 38s25-20 25-38c0-14-11-25-25-25z" fill={pin} />
      <path
        transform="translate(26.4 16.8) scale(1.15)"
        fill={letter}
        d="M10.5 8h5.4v8.6L24.2 8h5.8L22 18.2 30.6 28.5H24.6L15.9 19.2V28.5h-5.4V8Z"
      />
    </svg>
  );
}

export function BrandLogo({
  href = '/',
  className = '',
  size = 'md',
  tone = 'ink',
  wordmark = true,
}: BrandLogoProps) {
  const dim = sizes[size];
  const classes = ['kbc-logo', `kbc-logo-${tone}`, className].filter(Boolean).join(' ');

  const mark = (
    <span className="kbc-logo-mark" aria-hidden="true" style={{ width: dim.box, height: dim.box }}>
      <LogoMark tone={tone} />
    </span>
  );

  const label = wordmark ? (
    <span className="kbc-logo-word" style={{ fontSize: dim.type }}>
      <b>KBC</b>
      <span>Trip</span>
    </span>
  ) : (
    <span className="sr-only">KBC Trip</span>
  );

  if (!href) {
    return (
      <span className={classes} style={{ gap: dim.gap }}>
        {mark}
        {label}
      </span>
    );
  }

  return (
    <Link href={href} className={classes} style={{ gap: dim.gap }} aria-label="KBC Trip home">
      {mark}
      {label}
    </Link>
  );
}
