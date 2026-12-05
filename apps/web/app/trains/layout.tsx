import type { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'Trains | KBC Trip',
  description: 'Plan train trips and book on IRCTC. Check PNR and live train status on official Indian Railways pages.',
};

export default function TrainsLayout({ children }: { children: React.ReactNode }) {
  return children;
}
