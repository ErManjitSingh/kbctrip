import Link from 'next/link';
import { ArrowRight, BadgeCheck, Headphones, Mail, MapPin, Phone, ShieldCheck, Smartphone } from 'lucide-react';
import { BrandLogo } from './BrandLogo';
import { SITE } from '@/lib/constants';
import './site-footer.css';

const DESTINATIONS = ['Manali', 'Shimla', 'Kashmir', 'Goa', 'Kerala', 'Rajasthan', 'Dubai', 'Thailand'];

export function SiteFooter() {
  return (
    <footer className="kf">
      <div className="kf-wrap">
        <div className="kf-main">
          <div className="kf-brand">
            <BrandLogo tone="ink" size="lg" />
            <p>Verified stays across India. Hotels, packages and cabs in one account.</p>
            <ul className="kf-contact">
              <li>
                <span aria-hidden><Phone size={15} /></span>
                <a href={`tel:+${SITE.whatsappPhoneDigits}`}>{SITE.phone}</a>
              </li>
              <li>
                <span aria-hidden><Mail size={15} /></span>
                <a href={`mailto:${SITE.email}`}>{SITE.email}</a>
              </li>
              <li>
                <span aria-hidden><MapPin size={15} /></span>
                <address>{SITE.address}</address>
              </li>
            </ul>
            <Link prefetch={false} href="/app" className="kf-app">
              <Smartphone size={17} aria-hidden /> Get the KBC Trip app <ArrowRight size={15} aria-hidden />
            </Link>
          </div>

          <nav className="kf-col" aria-label="Travel services">
            <h2>Travel</h2>
            <Link prefetch={false} href="/hotels">Hotels</Link>
            <Link prefetch={false} href="/packages">Holiday packages</Link>
            <Link prefetch={false} href="/cabs">Cabs</Link>
            <Link prefetch={false} href="/flights">Flights</Link>
            <Link prefetch={false} href="/trains">Trains</Link>
            <Link prefetch={false} href="/buses">Buses</Link>
          </nav>

          <nav className="kf-col" aria-label="Popular destinations">
            <h2>Destinations</h2>
            {DESTINATIONS.map((d) => (
              <Link prefetch={false} key={d} href={`/packages?q=${encodeURIComponent(d)}`}>{d} packages</Link>
            ))}
          </nav>

          <nav className="kf-col" aria-label="Company information">
            <h2>Company</h2>
            <Link prefetch={false} href="/about">About us</Link>
            <Link prefetch={false} href="/offers">Offers</Link>
            <Link prefetch={false} href="/careers">Careers</Link>
            <Link prefetch={false} href="/contact">Contact</Link>
            <Link prefetch={false} href="/partner">List your hotel</Link>
          </nav>

          <nav className="kf-col" aria-label="Customer support">
            <h2>Support</h2>
            <Link prefetch={false} href="/help">Help centre</Link>
            <Link prefetch={false} href="/account/bookings">Manage booking</Link>
            <Link prefetch={false} href="/cancellation">Cancellations</Link>
            <Link prefetch={false} href="/safety">Safety</Link>
            <Link prefetch={false} href="/login">Sign in</Link>
          </nav>
        </div>

        <ul className="kf-trust" aria-label="Why book with KBC Trip">
          <li><BadgeCheck size={20} aria-hidden /><b>Verified stays</b><span>Every hotel is checked by our team</span></li>
          <li><ShieldCheck size={20} aria-hidden /><b>Secure payments</b><span>Safe checkout on every booking</span></li>
          <li><Headphones size={20} aria-hidden /><b>24/7 support</b><span>Real people, before and during your trip</span></li>
        </ul>

        <div className="kf-bottom">
          <span>© {new Date().getFullYear()} KBC Trip. All rights reserved.</span>
          <div className="kf-bottom-links">
            <Link prefetch={false} href="/terms">Terms</Link>
            <Link prefetch={false} href="/privacy">Privacy</Link>
            <Link prefetch={false} href="/cookies">Cookies</Link>
          </div>
          <span className="kf-locale">India · INR</span>
        </div>
      </div>
    </footer>
  );
}
