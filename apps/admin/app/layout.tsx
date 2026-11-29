import type { Metadata } from 'next';
import { AuthProvider } from '@/components/AuthProvider';
import { AuthShell } from '@/components/AuthShell';
import { ToastProvider } from '@/components/ui/Toast';
import './globals.css';

export const metadata: Metadata = {
  title: 'KBC Trip — Platform Ops',
  description: 'Marketplace operations console for KBC Trip.',
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body>
        <AuthProvider>
          <ToastProvider>
            <AuthShell>{children}</AuthShell>
          </ToastProvider>
        </AuthProvider>
      </body>
    </html>
  );
}
