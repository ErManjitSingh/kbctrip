import { SiteFooter } from "@/components/SiteFooter";

export type FooterProps = {
  className?: string;
};

/** Every page shares the homepage footer; kept as a wrapper so existing imports keep working. */
export function Footer(_props: FooterProps) {
  return <SiteFooter />;
}
