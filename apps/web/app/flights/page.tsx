import Link from 'next/link';
import { BadgeCheck, Headphones, Plane, Tag } from 'lucide-react';
import { SiteFooter } from '@/components/SiteFooter';
import { FlightSearchSection } from '@/components/flights/FlightSearchSection';

const ROUTES = [
  { from: 'DEL', to: 'GOI', label: 'Delhi to Goa' },
  { from: 'DEL', to: 'IXC', label: 'Delhi to Chandigarh' },
  { from: 'BOM', to: 'DEL', label: 'Mumbai to Delhi' },
  { from: 'DEL', to: 'BLR', label: 'Delhi to Bengaluru' },
  { from: 'DEL', to: 'DXB', label: 'Delhi to Dubai' },
  { from: 'BOM', to: 'GOI', label: 'Mumbai to Goa' },
];

const PERKS = [
  { icon: Tag, title: 'Best fare, no booking fee', text: 'We compare all major airlines and quote the lowest price.' },
  { icon: Headphones, title: 'Real person on call', text: 'Changes, refunds and baggage questions handled by our team.' },
  { icon: BadgeCheck, title: 'Confirmed ticket', text: 'You get the e-ticket on WhatsApp and email after booking.' },
];

function tomorrow() {
  const d = new Date(Date.now() + 86400000);
  return d.toISOString().slice(0, 10);
}

export default function FlightsPage() {
  const date = tomorrow();
  return (
    <div className="min-h-screen bg-[#f4f7ff]">
      <FlightSearchSection />

      <section className="mx-auto max-w-[1120px] px-4 py-10 sm:px-6">
        <h2 className="text-[22px] font-extrabold text-[#0f172a]">Popular routes</h2>
        <p className="mt-1 text-sm text-[#475569]">Tap a route to see fares for tomorrow.</p>
        <div className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          {ROUTES.map((r) => (
            <Link
              key={r.label}
              href={`/flights/results?from_code=${r.from}&to_code=${r.to}&trip_type=one_way&departure=${date}&adults=1&children=0&infants=0&cabin=economy`}
              className="group flex items-center gap-3 rounded-2xl border border-[#e3e9f7] bg-white p-4 shadow-[0_10px_30px_-22px_rgba(7,69,217,0.4)] transition hover:-translate-y-0.5 hover:border-[#0745d9]/40"
            >
              <span className="grid h-11 w-11 place-items-center rounded-xl bg-[#eef3ff] text-[#0745d9]">
                <Plane className="h-5 w-5" aria-hidden />
              </span>
              <span>
                <strong className="block text-[15px] text-[#0f172a]">{r.label}</strong>
                <span className="text-[12px] text-[#475569]">{r.from} → {r.to}</span>
              </span>
            </Link>
          ))}
        </div>

        <div className="mt-10 grid gap-4 sm:grid-cols-3">
          {PERKS.map(({ icon: Icon, title, text }) => (
            <div key={title} className="rounded-2xl border border-[#e3e9f7] bg-white p-5">
              <Icon className="h-6 w-6 text-[#0745d9]" aria-hidden />
              <strong className="mt-3 block text-[16px] text-[#0f172a]">{title}</strong>
              <p className="mt-1 text-[13px] leading-6 text-[#475569]">{text}</p>
            </div>
          ))}
        </div>
      </section>
      <SiteFooter />
    </div>
  );
}
