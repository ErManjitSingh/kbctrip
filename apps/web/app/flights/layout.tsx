import type { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'Flights | KBC Trip',
  description: 'Search domestic and international flights. Our team finds the best fare and books it for you.',
};

export default function FlightsLayout({ children }: { children: React.ReactNode }) {
  return children;
}
