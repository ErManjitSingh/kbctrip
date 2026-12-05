/** Vehicle photo for a cab option. Never falls back to a destination/landscape photo. */
const VEHICLE_URL = /(cab|fleet|vehicle|sedan|suv|innova|ertiga|dzire|swift|hatch|tempo|traveller|traveler|bus|muv|xuv|taxi|car[s_-])/i;

export function vehicleImageFor(name?: string | null, seats?: number | null, url?: string | null): string {
  if (url && VEHICLE_URL.test(url)) return url;
  const n = (name ?? "").toLowerCase();
  const s = seats ?? 0;
  if (/tempo|traveller|traveler|mini.?bus|bus/.test(n) || s >= 9) return "/images/cabs/fleet/tempo-white.png";
  if (/innova|crysta|muv/.test(n)) return "/images/cabs/fleet/innova-white.png";
  if (/ertiga|xl6/.test(n) || s === 7) return "/images/cabs/fleet/ertiga-white.png";
  if (/suv|xuv|scorpio|fortuner|6 ?seat/.test(n) || s === 6) return "/images/cabs/fleet/innova-white.png";
  if (/hatch|swift|alto|wagon|etios|mini/.test(n)) return "/images/cabs/fleet/hatchback-white.png";
  return "/images/cabs/fleet/sedan-white.png";
}
