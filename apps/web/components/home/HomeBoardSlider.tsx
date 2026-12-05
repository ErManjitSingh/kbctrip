'use client';

import { useEffect, useRef, useState } from 'react';
import Link from 'next/link';
import {
  ArrowRight, Building2, Camera, Car, ChevronLeft, ChevronRight, Crown, Footprints, Heart, Home, Landmark,
  Mountain, Ship, ShoppingBag, Star, Sun, TreePine, Utensils, Waves,
  type LucideIcon,
} from 'lucide-react';

type Feature = { icon: LucideIcon; label: string };

type Slide = {
  photo: string;
  alt: string;
  href: string;
  kicker: string;
  tagline: string;
  features: [Feature, Feature, Feature];
};

const INTERNATIONAL: Slide[] = [
  { photo: '/images/home/promo/dubai.jpg', alt: 'Dubai', href: '/packages?q=Dubai', kicker: 'International', tagline: 'Skyline, deserts & shopping', features: [{ icon: Building2, label: 'Luxury Stays' }, { icon: ShoppingBag, label: 'Shopping & Malls' }, { icon: Star, label: 'Top Attractions' }] },
  { photo: '/images/home/promo/thailand.jpg', alt: 'Thailand', href: '/packages?q=Thailand', kicker: 'International', tagline: 'Islands, beaches & nightlife', features: [{ icon: Waves, label: 'Island Hopping' }, { icon: Sun, label: 'Beaches' }, { icon: Utensils, label: 'Street Food' }] },
  { photo: '/images/home/promo/singapore.jpg', alt: 'Singapore', href: '/packages?q=Singapore', kicker: 'International', tagline: 'City of gardens & lights', features: [{ icon: Building2, label: 'City Tours' }, { icon: ShoppingBag, label: 'Shopping' }, { icon: Star, label: 'Attractions' }] },
  { photo: '/images/home/promo/malaysia.jpg', alt: 'Malaysia', href: '/packages?q=Malaysia', kicker: 'International', tagline: 'Towers, islands & rainforest', features: [{ icon: Building2, label: 'Kuala Lumpur' }, { icon: Waves, label: 'Langkawi' }, { icon: TreePine, label: 'Nature' }] },
  { photo: '/images/home/promo/bali.jpg', alt: 'Bali', href: '/packages?q=Bali', kicker: 'International', tagline: 'Temples, surf & serenity', features: [{ icon: Landmark, label: 'Temples' }, { icon: Waves, label: 'Beaches' }, { icon: Heart, label: 'Honeymoon' }] },
  { photo: '/images/home/promo/vietnam.jpg', alt: 'Vietnam', href: '/packages?q=Vietnam', kicker: 'International', tagline: 'Bays, culture & cuisine', features: [{ icon: Waves, label: 'Ha Long Bay' }, { icon: Landmark, label: 'Culture' }, { icon: Utensils, label: 'Local Food' }] },
];

const DOMESTIC: Slide[] = [
  { photo: '/images/home/promo/himachal.jpg', alt: 'Himachal', href: '/packages?q=Himachal', kicker: 'Domestic', tagline: 'Mountains, Adventure & Peace', features: [{ icon: Mountain, label: 'Stays' }, { icon: Footprints, label: 'Treks' }, { icon: Car, label: 'Cabs' }] },
  { photo: '/images/home/promo/kashmir.jpg', alt: 'Kashmir', href: '/hotels?city=Kashmir', kicker: 'Domestic', tagline: 'Heaven on Earth', features: [{ icon: Home, label: 'Stays' }, { icon: Ship, label: 'Houseboats' }, { icon: Camera, label: 'Sightseeing' }] },
  { photo: '/images/home/promo/rajasthan.jpg', alt: 'Rajasthan', href: '/packages?q=Rajasthan', kicker: 'Domestic', tagline: 'Royal Heritage & Culture', features: [{ icon: Landmark, label: 'Forts' }, { icon: Sun, label: 'Desert Safari' }, { icon: Crown, label: 'Luxury Stays' }] },
  { photo: '/images/home/promo/uttarakhand.jpg', alt: 'Uttarakhand', href: '/hotels?city=Uttarakhand', kicker: 'Domestic', tagline: 'Temples, Treks & Tranquility', features: [{ icon: Landmark, label: 'Char Dham' }, { icon: Mountain, label: 'Adventure' }, { icon: TreePine, label: 'Nature' }] },
  { photo: '/images/home/promo/goa.jpg', alt: 'Goa', href: '/hotels?city=Goa', kicker: 'Domestic', tagline: 'Sun, Sand & Nightlife', features: [{ icon: Sun, label: 'Beaches' }, { icon: Home, label: 'Resorts' }, { icon: Utensils, label: 'Seafood' }] },
  { photo: '/images/home/promo/kerala.jpg', alt: 'Kerala', href: '/hotels?city=Kerala', kicker: 'Domestic', tagline: 'Backwaters & Greenery', features: [{ icon: Ship, label: 'Houseboats' }, { icon: TreePine, label: 'Hill Stations' }, { icon: Heart, label: 'Ayurveda' }] },
];

function PromoSlider({
  slides,
  label,
  interval,
  className,
  start = 0,
}: {
  slides: Slide[];
  label: string;
  interval: number;
  className: string;
  start?: number;
}) {
  const [index, setIndex] = useState(start);
  const [paused, setPaused] = useState(false);
  const drag = useRef(0);

  useEffect(() => {
    if (paused) return;
    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
    const timer = window.setInterval(() => {
      setIndex((current) => (current + 1) % slides.length);
    }, interval);
    return () => window.clearInterval(timer);
  }, [paused, interval, slides.length]);

  const go = (next: number) => {
    setIndex((next + slides.length) % slides.length);
  };

  return (
    <div
      className={`home-promo ${className}`}
      aria-roledescription="carousel"
      aria-label={label}
      onMouseEnter={() => setPaused(true)}
      onMouseLeave={() => setPaused(false)}
    >
      <div className="home-promo-viewport">
        <div
          className="home-promo-track"
          style={{ transform: `translateX(-${index * 100}%)` }}
          onPointerDown={(event) => {
            const startX = event.clientX;
            const target = event.currentTarget;
            const finish = (end: PointerEvent) => {
              target.removeEventListener('pointerup', finish);
              drag.current = end.clientX - startX;
              if (drag.current > 48) go(index - 1);
              if (drag.current < -48) go(index + 1);
            };
            target.addEventListener('pointerup', finish);
          }}
        >
          {slides.map((slide, slideIndex) => {
            const distance = Math.min(
              (slideIndex - index + slides.length) % slides.length,
              (index - slideIndex + slides.length) % slides.length,
            );
            const current = slideIndex === index;
            return (
              <div className="home-promo-slide" key={slide.photo} aria-hidden={!current}>
                <Link
                  href={slide.href}
                  tabIndex={current ? 0 : -1}
                  onClick={(event) => {
                    if (Math.abs(drag.current) > 48) event.preventDefault();
                  }}
                >
                  <span className="promo-card">
                    {distance <= 1 ? (
                      <img
                        className="promo-photo"
                        src={slide.photo}
                        alt=""
                        loading={current ? 'eager' : 'lazy'}
                        decoding="async"
                        fetchPriority={current ? 'high' : 'low'}
                      />
                    ) : null}
                    <span className="promo-copy">
                      <b className="promo-kicker">{slide.kicker}</b>
                      <strong className="promo-title">{slide.alt}</strong>
                      <em className="promo-tag">{slide.tagline}</em>
                      <span className="promo-feats">
                        {slide.features.map(({ icon: Icon, label }) => (
                          <span key={label}><Icon size={18} aria-hidden />{label}</span>
                        ))}
                      </span>
                    </span>
                    <span className="promo-go" aria-hidden><ArrowRight size={20} /></span>
                  </span>
                </Link>
              </div>
            );
          })}
        </div>
      </div>

      <button className="home-promo-nav is-prev" type="button" aria-label={`Previous ${label}`} onClick={() => go(index - 1)}>
        <ChevronLeft size={16} />
      </button>
      <button className="home-promo-nav is-next" type="button" aria-label={`Next ${label}`} onClick={() => go(index + 1)}>
        <ChevronRight size={16} />
      </button>

      <div className="home-promo-dots" role="tablist" aria-label={`${label} slides`}>
        {slides.map((slide, slideIndex) => (
          <button
            key={slide.photo}
            type="button"
            role="tab"
            aria-label={`${slide.alt}`}
            aria-selected={slideIndex === index}
            className={slideIndex === index ? 'is-active' : undefined}
            onClick={() => go(slideIndex)}
          />
        ))}
      </div>
    </div>
  );
}

export function HomeBoardSlider({ className = '' }: { className?: string }) {
  return (
    <section className={`home-board page-width ${className}`.trim()} aria-label="Trip deals">
      <div className="home-board-row">
        <PromoSlider slides={INTERNATIONAL} label="International trips" interval={5200} className="is-international" />
        <PromoSlider slides={DOMESTIC} label="Domestic trips" interval={3800} className="is-domestic" />
      </div>
    </section>
  );
}
