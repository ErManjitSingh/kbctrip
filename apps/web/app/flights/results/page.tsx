import Link from 'next/link';
import { ArrowRight, CalendarDays, MessageCircle, Phone, Plane, Users } from 'lucide-react';
import { SiteFooter } from '@/components/SiteFooter';
import { AIRPORTS, CABIN_CLASS_LABELS, type CabinClass } from '@/lib/flight-api';
import { SITE } from '@/lib/constants';

type Q = Record<string, string | undefined>;

function airport(code?: string) {
  const a = AIRPORTS.find((x) => x.code === code);
  return { code: code ?? '', city: a?.city ?? code ?? '', name: a?.name ?? '' };
}

export default async function FlightResultsPage({ searchParams }: { searchParams: Promise<Q> }) {
  const q = await searchParams;
  const from = airport(q.from_code);
  const to = airport(q.to_code);
  const cabin = CABIN_CLASS_LABELS[(q.cabin as CabinClass) ?? 'economy'] ?? 'Economy';
  const pax = Number(q.adults ?? 1) + Number(q.children ?? 0) + Number(q.infants ?? 0);
  const dateLabel = q.departure
    ? new Date(q.departure + 'T00:00:00').toLocaleDateString('en-IN', { weekday: 'short', day: 'numeric', month: 'short', year: 'numeric' })
    : 'Flexible date';
  const text = `Hi KBC Trip, I need a flight quote: ${from.city} (${from.code}) to ${to.city} (${to.code}), ${dateLabel}${q.return_date ? `, return ${q.return_date}` : ''}, ${pax} traveller(s), ${cabin}.`;
  const wa = `https://wa.me/${SITE.whatsappPhoneDigits}?text=${encodeURIComponent(text)}`;

  return (
    <div className="min-h-screen bg-[#f4f7ff]">
      <section className="bg-gradient-to-br from-[#0636b0] via-[#0745d9] to-[#3d6be8] px-4 py-10 text-white sm:px-6">
        <div className="mx-auto max-w-[1120px]">
          <p className="flex items-center gap-2 text-[13px] font-semibold text-white/85">
            <Plane className="h-4 w-4" aria-hidden /> Your flight search
          </p>
          <div className="mt-3 flex flex-wrap items-center gap-x-4 gap-y-2">
            <div>
              <p className="text-[28px] font-extrabold leading-tight">{from.city}</p>
              <p className="text-[13px] text-white/75">{from.code}</p>
            </div>
            <ArrowRight className="h-6 w-6 text-white/80" aria-hidden />
            <div>
              <p className="text-[28px] font-extrabold leading-tight">{to.city}</p>
              <p className="text-[13px] text-white/75">{to.code}</p>
            </div>
          </div>
          <div className="mt-4 flex flex-wrap gap-2 text-[13px] font-semibold">
            <span className="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1.5"><CalendarDays className="h-4 w-4" aria-hidden />{dateLabel}</span>
            <span className="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1.5"><Users className="h-4 w-4" aria-hidden />{pax} traveller{pax > 1 ? 's' : ''}</span>
            <span className="rounded-full bg-white/15 px-3 py-1.5">{cabin}</span>
          </div>
        </div>
      </section>

      <section className="mx-auto max-w-[1120px] px-4 py-10 sm:px-6">
        <div className="rounded-3xl border border-[#e3e9f7] bg-white p-6 shadow-[0_18px_44px_-28px_rgba(7,69,217,0.45)] sm:p-8">
          <h1 className="text-[22px] font-extrabold text-[#0f172a]">Get the best fare for this trip</h1>
          <p className="mt-2 max-w-2xl text-[14px] leading-6 text-[#475569]">
            Fares change every few minutes. Send us your search and our team replies with the lowest price across all
            airlines, then books and sends your e-ticket. No booking fee.
          </p>
          <div className="mt-5 flex flex-col gap-3 sm:flex-row">
            <a href={wa} target="_blank" rel="noopener noreferrer"
              className="inline-flex items-center justify-center gap-2 rounded-xl bg-gradient-to-br from-[#0745d9] to-[#3d6be8] px-6 py-3.5 text-[15px] font-extrabold text-white shadow-[0_14px_26px_-14px_rgba(7,69,217,0.85)] transition hover:from-[#0636b0] hover:to-[#0745d9]">
              <MessageCircle className="h-4 w-4" aria-hidden /> Get quote on WhatsApp
            </a>
            <a href={`tel:+${SITE.whatsappPhoneDigits}`}
              className="inline-flex items-center justify-center gap-2 rounded-xl border border-[#c5d4ff] bg-white px-6 py-3.5 text-[15px] font-bold text-[#0745d9] transition hover:border-[#0745d9]">
              <Phone className="h-4 w-4" aria-hidden /> Call {SITE.phone}
            </a>
          </div>
          <Link href="/flights" className="mt-5 inline-block text-[13px] font-semibold text-[#0745d9] hover:underline">
            Change search
          </Link>
        </div>
      </section>
      <SiteFooter />
    </div>
  );
}
