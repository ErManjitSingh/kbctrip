import { SiteFooter } from '@/components/SiteFooter';
import { IrctcHandoff } from '@/components/trains/irctc-handoff';

export default async function TrainsResultsPage({
  searchParams,
}: {
  searchParams: Promise<{ from?: string; to?: string; date?: string; class?: string }>;
}) {
  const params = await searchParams;
  const from = (params.from || 'NDLS').toUpperCase();
  const to = (params.to || 'BCT').toUpperCase();
  const date = params.date || '';
  const coachClass = (params.class || 'ALL').toUpperCase();

  return (
    <div className="min-h-screen bg-[#f4f7ff]">
      <main className="mx-auto max-w-[1120px] px-4 py-8 sm:px-6">
        <IrctcHandoff from={from} to={to} date={date} coachClass={coachClass} />
      </main>
      <SiteFooter />
    </div>
  );
}
