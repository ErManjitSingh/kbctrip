'use client';

import { useState } from 'react';
import { ArrowRight, CalendarDays, Check, Copy, ExternalLink, ShieldCheck, Train } from 'lucide-react';
import { CLASSES, POPULAR_STATIONS, TrainSearchBar } from '@/components/trains/TrainSearchBar';
import { formatIsoToDisplay, IRCTC_BOOK_URL } from '@/lib/trains-client';

type Props = { from: string; to: string; date: string; coachClass: string };

function stationLabel(code: string) {
  const station = POPULAR_STATIONS.find((s) => s.code === code);
  return station ? station.name : code;
}

function CopyChip({ label, value }: { label: string; value: string }) {
  const [done, setDone] = useState(false);
  return (
    <button
      type="button"
      onClick={() => {
        void navigator.clipboard?.writeText(value).then(() => {
          setDone(true);
          window.setTimeout(() => setDone(false), 1500);
        });
      }}
      className="inline-flex items-center gap-1.5 rounded-full border border-[#c5d4ff] bg-white px-3 py-1.5 text-[12px] font-semibold text-[#0745d9] transition hover:border-[#0745d9] hover:bg-[#eef3ff]"
      aria-label={`Copy ${label}`}
    >
      {done ? <Check className="h-3.5 w-3.5" aria-hidden /> : <Copy className="h-3.5 w-3.5" aria-hidden />}
      {done ? 'Copied' : value}
    </button>
  );
}

export function IrctcHandoff({ from, to, date, coachClass }: Props) {
  const [copied, setCopied] = useState(false);
  const fromName = stationLabel(from);
  const toName = stationLabel(to);
  const dateLabel = date ? formatIsoToDisplay(date) : 'Any date';
  const classLabel = CLASSES.find((c) => c.value === coachClass)?.label ?? coachClass;
  const summary = `From: ${fromName} (${from}) | To: ${toName} (${to}) | Date: ${dateLabel} | Class: ${classLabel}`;

  const copyAll = () => {
    void navigator.clipboard?.writeText(summary).then(() => {
      setCopied(true);
      window.setTimeout(() => setCopied(false), 1800);
    });
  };

  return (
    <div className="space-y-6">
      <TrainSearchBar initialFrom={from} initialTo={to} initialDate={date} initialClass={coachClass} />

      <section className="overflow-hidden rounded-3xl border border-[#e3e9f7] bg-white shadow-[0_18px_44px_-28px_rgba(7,69,217,0.45)]">
        <div className="bg-gradient-to-br from-[#0636b0] via-[#0745d9] to-[#3d6be8] px-5 py-6 text-white sm:px-8">
          <p className="flex items-center gap-2 text-[13px] font-semibold text-white/85">
            <Train className="h-4 w-4" aria-hidden /> Your train search
          </p>
          <div className="mt-3 flex flex-wrap items-center gap-x-4 gap-y-2">
            <div>
              <p className="text-[26px] font-extrabold leading-tight sm:text-[30px]">{fromName}</p>
              <p className="text-[13px] text-white/75">{from}</p>
            </div>
            <ArrowRight className="h-6 w-6 text-white/80" aria-hidden />
            <div>
              <p className="text-[26px] font-extrabold leading-tight sm:text-[30px]">{toName}</p>
              <p className="text-[13px] text-white/75">{to}</p>
            </div>
          </div>
          <div className="mt-4 flex flex-wrap gap-2 text-[13px] font-semibold">
            <span className="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1.5">
              <CalendarDays className="h-4 w-4" aria-hidden /> {dateLabel}
            </span>
            <span className="rounded-full bg-white/15 px-3 py-1.5">{classLabel}</span>
          </div>
        </div>

        <div className="grid gap-6 px-5 py-6 sm:px-8 lg:grid-cols-[1.2fr_1fr]">
          <div>
            <h2 className="text-[18px] font-extrabold text-[#0f172a]">Book this train on IRCTC</h2>
            <p className="mt-1 text-[14px] leading-6 text-[#475569]">
              Train tickets are sold only on IRCTC, the official Indian Railways site. Copy your details, then pick a
              train, check seats and pay there.
            </p>
            <ol className="mt-4 space-y-3 text-[14px] text-[#0f172a]">
              {[
                'Sign in to your IRCTC account.',
                'Enter the stations, date and class shown here.',
                'Choose a train, add passengers and pay on IRCTC.',
              ].map((step, i) => (
                <li key={step} className="flex items-start gap-3">
                  <span className="grid h-6 w-6 shrink-0 place-items-center rounded-full bg-[#eef3ff] text-[12px] font-bold text-[#0745d9]">
                    {i + 1}
                  </span>
                  <span className="pt-0.5">{step}</span>
                </li>
              ))}
            </ol>
          </div>

          <div className="rounded-2xl bg-[#f4f7ff] p-4 sm:p-5">
            <p className="text-[13px] font-semibold text-[#475569]">Tap to copy</p>
            <div className="mt-2 flex flex-wrap gap-2">
              <CopyChip label="from station" value={from} />
              <CopyChip label="to station" value={to} />
              {date ? <CopyChip label="date" value={dateLabel} /> : null}
            </div>
            <button
              type="button"
              onClick={copyAll}
              className="mt-4 inline-flex w-full items-center justify-center gap-2 rounded-xl border border-[#c5d4ff] bg-white px-4 py-3 text-[14px] font-bold text-[#0745d9] transition hover:border-[#0745d9]"
            >
              {copied ? <Check className="h-4 w-4" aria-hidden /> : <Copy className="h-4 w-4" aria-hidden />}
              {copied ? 'Details copied' : 'Copy all details'}
            </button>
            <a
              href={IRCTC_BOOK_URL}
              target="_blank"
              rel="noopener noreferrer"
              className="mt-3 inline-flex w-full items-center justify-center gap-2 rounded-xl bg-gradient-to-br from-[#0745d9] to-[#3d6be8] px-4 py-3.5 text-[15px] font-extrabold text-white shadow-[0_14px_26px_-14px_rgba(7,69,217,0.85)] transition hover:from-[#0636b0] hover:to-[#0745d9]"
            >
              Continue to IRCTC <ExternalLink className="h-4 w-4" aria-hidden />
            </a>
            <p className="mt-3 flex items-start gap-1.5 text-[12px] leading-5 text-[#64748b]">
              <ShieldCheck className="mt-0.5 h-3.5 w-3.5 shrink-0 text-[#0745d9]" aria-hidden />
              Opens irctc.co.in in a new tab. Payment and tickets are handled by IRCTC.
            </p>
          </div>
        </div>
      </section>
    </div>
  );
}
