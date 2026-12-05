import Link from 'next/link';
import { Activity, Search, Ticket } from 'lucide-react';
import { SiteFooter } from '@/components/SiteFooter';
import { TrainSearchBar } from '@/components/trains/TrainSearchBar';
import { IRCTC_BOOK_URL } from '@/lib/trains-client';

type TrainsHomePageProps = {
  searchParams?: Promise<{ date?: string; from?: string; to?: string; class?: string }> | {
    date?: string;
    from?: string;
    to?: string;
    class?: string;
  };
};

export default async function TrainsHomePage({ searchParams }: TrainsHomePageProps) {
  const params = searchParams instanceof Promise ? await searchParams : searchParams;
  const initialDate = params?.date?.trim() || undefined;
  const initialFrom = params?.from?.trim() || undefined;
  const initialTo = params?.to?.trim() || undefined;
  const initialClass = params?.class?.trim() || undefined;

  return (
    <div className="min-h-screen bg-[#f4f7fb]">
      <section className="relative overflow-hidden bg-gradient-to-br from-[#0f294d] via-[#163a6b] to-[#1e4d8c] text-white">
        <div className="pointer-events-none absolute inset-0 opacity-30" style={{ backgroundImage: 'radial-gradient(circle at 80% 20%, #0745d9 0%, transparent 45%)' }} />
        <div className="relative mx-auto max-w-[1120px] px-4 pb-16 pt-10 sm:px-6 sm:pt-14">
          <p className="text-xs font-bold uppercase tracking-[0.16em] text-white/70">Indian Railways</p>
          <h1 className="mt-2 max-w-xl text-3xl font-extrabold tracking-tight sm:text-4xl">
            Plan your train trip, book on IRCTC.
          </h1>
          <p className="mt-3 max-w-2xl text-sm text-white/80 sm:text-base">
            Pick your stations, date and class here. We take you to IRCTC, the official Indian Railways site, with your details ready to copy.
          </p>
          <div className="mt-8">
            <TrainSearchBar
              initialFrom={initialFrom}
              initialTo={initialTo}
              initialDate={initialDate}
              initialClass={initialClass}
            />
          </div>
        </div>
      </section>

      <section className="mx-auto max-w-[1120px] px-4 py-10 sm:px-6">
        <div className="grid gap-4 sm:grid-cols-3">
          <Link href="/trains/pnr" className="rounded-2xl border border-[#e6ebf2] bg-white p-5 shadow-sm transition hover:border-[#0745d9]/40 hover:shadow-md">
            <Ticket className="h-6 w-6 text-[#0745d9]" />
            <strong className="mt-3 block text-lg text-[#0f294d]">PNR status</strong>
            <span className="mt-1 block text-sm text-slate-500">Check chart and berth status for your 10-digit PNR on Indian Railways.</span>
          </Link>
          <Link href="/trains/live" className="rounded-2xl border border-[#e6ebf2] bg-white p-5 shadow-sm transition hover:border-[#0745d9]/40 hover:shadow-md">
            <Activity className="h-6 w-6 text-[#0745d9]" />
            <strong className="mt-3 block text-lg text-[#0f294d]">Live board</strong>
            <span className="mt-1 block text-sm text-slate-500">Track a running train on NTES, the official enquiry service.</span>
          </Link>
          <a href={IRCTC_BOOK_URL} target="_blank" rel="noopener noreferrer" className="rounded-2xl border border-[#e6ebf2] bg-white p-5 shadow-sm transition hover:border-[#0745d9]/40 hover:shadow-md">
            <Search className="h-6 w-6 text-[#0745d9]" />
            <strong className="mt-3 block text-lg text-[#0f294d]">Seats & fares</strong>
            <span className="mt-1 block text-sm text-slate-500">Check live seat availability and fares on IRCTC before you book.</span>
          </a>
        </div>
      </section>

      <SiteFooter />
    </div>
  );
}
