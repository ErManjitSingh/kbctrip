import { Activity } from 'lucide-react';
import { SiteFooter } from '@/components/SiteFooter';
import { OfficialLinkCard } from '@/components/trains/official-link-card';
import { NTES_LIVE_URL } from '@/lib/trains-client';

export default function TrainsLivePage() {
  return (
    <div className="min-h-screen bg-[#f4f7ff]">
      <main className="mx-auto max-w-[1120px] px-4 py-12 sm:px-6">
        <OfficialLinkCard
          icon={Activity}
          title="Track a train live"
          body="See running status, delays and station arrivals on NTES, the official Indian Railways train enquiry service."
          href={NTES_LIVE_URL}
          cta="Open live train status"
          site="enquiry.indianrail.gov.in"
        />
      </main>
      <SiteFooter />
    </div>
  );
}
