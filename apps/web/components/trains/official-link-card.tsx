import type { LucideIcon } from 'lucide-react';
import { ExternalLink } from 'lucide-react';

type Props = {
  icon: LucideIcon;
  title: string;
  body: string;
  href: string;
  cta: string;
  site: string;
};

/** Hand-off to an official Indian Railways page; KBC Trip does not fetch train data itself. */
export function OfficialLinkCard({ icon: Icon, title, body, href, cta, site }: Props) {
  return (
    <section className="mx-auto max-w-[640px] overflow-hidden rounded-3xl border border-[#e3e9f7] bg-white text-center shadow-[0_18px_44px_-28px_rgba(7,69,217,0.45)]">
      <div className="bg-gradient-to-br from-[#0636b0] via-[#0745d9] to-[#3d6be8] px-6 pb-8 pt-9 text-white">
        <span className="mx-auto grid h-14 w-14 place-items-center rounded-2xl bg-white/15">
          <Icon className="h-7 w-7" aria-hidden />
        </span>
        <h1 className="mt-4 text-[26px] font-extrabold leading-tight sm:text-[30px]">{title}</h1>
      </div>
      <div className="px-6 py-7">
        <p className="mx-auto max-w-md text-[15px] leading-7 text-[#475569]">{body}</p>
        <a
          href={href}
          target="_blank"
          rel="noopener noreferrer"
          className="mt-6 inline-flex items-center justify-center gap-2 rounded-xl bg-gradient-to-br from-[#0745d9] to-[#3d6be8] px-6 py-3.5 text-[15px] font-extrabold text-white shadow-[0_14px_26px_-14px_rgba(7,69,217,0.85)] transition hover:from-[#0636b0] hover:to-[#0745d9]"
        >
          {cta} <ExternalLink className="h-4 w-4" aria-hidden />
        </a>
        <p className="mt-3 text-[12px] text-[#64748b]">Opens {site} in a new tab.</p>
      </div>
    </section>
  );
}
