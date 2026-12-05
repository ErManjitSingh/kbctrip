'use client';

import { useEffect } from 'react';

/**
 * Adds a slow left-to-right "mirror shine" sweep to the site's solid blue / teal call-to-action
 * buttons. It looks at computed styles, so it covers Tailwind and plain-CSS buttons alike.
 */
const TARGETS: Array<[number, number, number]> = [
  [7, 69, 217], // Porter blue
  [6, 54, 176], // pressed blue
  [61, 107, 232],
  [15, 118, 110], // teal primary
];
const GRADIENT_HINTS = ['rgb(7, 69, 217)', 'rgb(6, 54, 176)', 'rgb(15, 118, 110)'];

function parseColor(value: string): [number, number, number] | null {
  const m = value.match(/rgba?\(([^)]+)\)/);
  if (!m) return null;
  const p = m[1].split(/[\s,/]+/).filter(Boolean).map(Number);
  if (p.length >= 4 && p[3] < 0.9) return null;
  return [p[0], p[1], p[2]];
}

function isBrandColour(c: [number, number, number]) {
  return TARGETS.some((t) => Math.abs(c[0] - t[0]) + Math.abs(c[1] - t[1]) + Math.abs(c[2] - t[2]) < 40);
}

function pseudoIsFree(el: Element, pseudo: '::after' | '::before') {
  const content = getComputedStyle(el, pseudo).content;
  return !content || content === 'none' || content === 'normal';
}

function decorate(el: HTMLElement) {
  if (el.dataset.shine) return;
  const rect = el.getBoundingClientRect();
  if (rect.width === 0 || rect.height === 0) return; // not laid out yet, try again later
  el.dataset.shine = '0';
  if (rect.width < 64 || rect.height < 30 || rect.height > 76) return;
  const cs = getComputedStyle(el);
  const solid = parseColor(cs.backgroundColor);
  const brand =
    (solid && isBrandColour(solid)) ||
    (cs.backgroundImage.includes('gradient') && GRADIENT_HINTS.some((h) => cs.backgroundImage.includes(h)));
  if (!brand) return;
  const pseudo = pseudoIsFree(el, '::after') ? 'a' : pseudoIsFree(el, '::before') ? 'b' : null;
  if (!pseudo) return;
  if (cs.position === 'static') el.style.position = 'relative';
  el.classList.add('kbc-shine', pseudo === 'a' ? 'kbc-shine-a' : 'kbc-shine-b');
  el.dataset.shine = '1';
}

function scan() {
  document
    .querySelectorAll<HTMLElement>(
      'button, a, [role="button"], input[type="submit"], [class*="btn"], [class*="cta"], [class*="submit"]',
    )
    .forEach(decorate);
}

export function ButtonShine() {
  useEffect(() => {
    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
    let timer: number | undefined;
    const schedule = () => {
      window.clearTimeout(timer);
      timer = window.setTimeout(scan, 350);
    };
    schedule();
    const observer = new MutationObserver(schedule);
    observer.observe(document.body, { childList: true, subtree: true });
    window.addEventListener('load', schedule);
    return () => {
      window.clearTimeout(timer);
      observer.disconnect();
      window.removeEventListener('load', schedule);
    };
  }, []);

  return null;
}
