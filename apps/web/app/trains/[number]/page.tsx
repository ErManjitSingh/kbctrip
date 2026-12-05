import { Train } from 'lucide-react';
import { SiteFooter } from '@/components/SiteFooter';
import { OfficialLinkCard } from '@/components/trains/official-link-card';
import { NTES_LIVE_URL } from '@/lib/trains-client';

export default async function TrainDetailPage({ params }: { params: Promise<{ number: string }> }) {
  const { number } = await params;
  const train = number.replace(/\D/g, '').slice(0, 5) || number;

  return (
    <div className="min-h-screen bg-[#f4f7ff]">
      <main className="mx-auto max-w-[1120px] px-4 py-12 sm:px-6">
        <OfficialLinkCard
          icon={Train}
          title={`Train ${train}`}
          body={`Search train ${train} on NTES, the official Indian Railways enquiry service, for its schedule, route and live running status.`}
          href={NTES_LIVE_URL}
          cta="Open train schedule"
          site="enquiry.indianrail.gov.in"
        />
      </main>
      <SiteFooter />
    </div>
  );
}
