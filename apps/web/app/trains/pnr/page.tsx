import { Ticket } from 'lucide-react';
import { SiteFooter } from '@/components/SiteFooter';
import { OfficialLinkCard } from '@/components/trains/official-link-card';
import { PNR_STATUS_URL } from '@/lib/trains-client';

export default function TrainsPnrPage() {
  return (
    <div className="min-h-screen bg-[#f4f7ff]">
      <main className="mx-auto max-w-[1120px] px-4 py-12 sm:px-6">
        <OfficialLinkCard
          icon={Ticket}
          title="Check your PNR status"
          body="Enter your 10-digit PNR on the official Indian Railways enquiry page to see your coach, berth and chart status."
          href={PNR_STATUS_URL}
          cta="Check PNR on Indian Railways"
          site="indianrail.gov.in"
        />
      </main>
      <SiteFooter />
    </div>
  );
}
