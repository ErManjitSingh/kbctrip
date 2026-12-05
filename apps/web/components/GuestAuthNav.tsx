'use client';

import Link from 'next/link';
import { useGuestAuth } from './GuestAuthProvider';

export function GuestAuthNav({ variant = 'catalog' }: { variant?: 'home' | 'catalog' }) {
  const { ready, guest, signOut } = useGuestAuth();

  if (!ready) {
    return <span className={variant === 'home' ? 'login-button' : 'auth-chip'}>…</span>;
  }

  if (guest) {
    return (
      <div className={`auth-session ${variant === 'home' ? 'auth-session-home' : ''}`}>
        <Link href="/account" className="auth-avatar" aria-label="Open My account">
          <b>{guest.name.slice(0, 1).toUpperCase()}</b>
          <span>{guest.name.split(' ')[0]}</span>
        </Link>
        <Link href="/account/bookings">My trips</Link>
        <button type="button" onClick={signOut}>
          Logout
        </button>
      </div>
    );
  }

  if (variant === 'home') {
    return (
      <Link href="/login" className="login-button" aria-label="Sign in">
        <span className="signin-text">Sign in</span>
        <svg className="signin-avatar" viewBox="0 0 40 40" aria-hidden>
          <circle cx="20" cy="15" r="6.6" fill="#fff" />
          <path d="M6.5 35.5c0-7.4 6-12 13.5-12s13.5 4.6 13.5 12c-3.6 2.6-8.2 4-13.5 4s-9.9-1.4-13.5-4Z" fill="#fff" />
        </svg>
      </Link>
    );
  }

  return (
    <Link href="/login" className="auth-chip">
      Sign in
    </Link>
  );
}
