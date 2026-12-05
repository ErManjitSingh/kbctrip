"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { Check, Heart, MapPin, Star } from "lucide-react";
import { HotelCardGallery } from "@/components/hotels/hotel-card-gallery";
import { HotelTagBadgeList } from "@/components/hotels/hotel-tag-badge";
import { hotelDetailHref, hotelListingKey, type HotelBookingQueryParams, type HotelListing } from "@/lib/hotels-catalog";
import { cn, formatInrAmount } from "@/lib/utils";

type HotelResultCardProps = {
  hotel: HotelListing;
  bookingContext?: HotelBookingQueryParams;
  className?: string;
};

function cityLabelFromSlug(slug: string): string {
  return slug
    .replace(/^hotel-in-/, "")
    .split("-")
    .filter(Boolean)
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
    .join(" ");
}

function formatDistanceKm(distance?: number | null): string | null {
  if (distance == null || !Number.isFinite(distance) || distance <= 0 || distance > 500) {
    return null;
  }
  return `${distance.toFixed(1)} km`;
}

export function HotelResultCard({ hotel, bookingContext, className }: HotelResultCardProps) {
  const router = useRouter();
  const amenityLine = [...hotel.amenities, `+ ${hotel.amenityMoreCount} More`].join(" • ");
  const cityLabel = cityLabelFromSlug(hotel.citySlug);
  const detailBaseHref = hotelDetailHref(hotel.citySlug, hotelListingKey(hotel));
  const bookingQuery = new URLSearchParams();
  if (bookingContext?.check_in) bookingQuery.set("check_in", bookingContext.check_in);
  if (bookingContext?.check_out) bookingQuery.set("check_out", bookingContext.check_out);
  if (bookingContext?.rooms != null) bookingQuery.set("rooms", String(bookingContext.rooms));
  if (bookingContext?.guests != null) bookingQuery.set("guests", String(bookingContext.guests));
  if (bookingContext?.children != null) bookingQuery.set("children", String(bookingContext.children));
  const detailHref = bookingQuery.size ? `${detailBaseHref}?${bookingQuery}` : detailBaseHref;

  return (
    <article
      className={cn(
        "group relative cursor-pointer overflow-hidden rounded-2xl border border-[#e3e9f7] bg-white shadow-[0_10px_30px_-20px_rgba(7,69,217,0.35)] transition hover:-translate-y-0.5 hover:border-[#0745d9]/30 hover:shadow-[0_22px_44px_-22px_rgba(7,69,217,0.5)]",
        className,
      )}
      role="link"
      tabIndex={0}
      onClick={() => router.push(detailHref)}
      onKeyDown={(e) => {
        if (e.key === "Enter" || e.key === " ") {
          e.preventDefault();
          router.push(detailHref);
        }
      }}
    >
      <div className="flex flex-col lg:flex-row">
        <div className="relative z-10 w-full shrink-0 border-b border-[#e8eefb] p-2.5 lg:w-[240px] lg:border-b-0 lg:border-r lg:border-[#e8eefb] xl:w-[260px]">
          <HotelCardGallery
            hotelId={hotel.id}
            hotelName={hotel.name}
            images={hotel.images}
            dealOfDay={hotel.dealOfDay}
          />
        </div>

        <div className="relative z-10 min-w-0 flex-1 p-3 sm:p-4">
          <div className="flex flex-wrap items-start gap-2">
            <h3 className="text-lg font-extrabold tracking-tight text-[#0f172a] sm:text-[22px]">{hotel.name}</h3>
            <span className="flex items-center gap-0.5" aria-label={`${hotel.stars} star hotel`}>
              {Array.from({ length: hotel.stars }).map((_, i) => (
                <Star key={i} className="h-3.5 w-3.5 fill-[#FFC107] text-[#FFC107]" aria-hidden />
              ))}
            </span>
          </div>

          <p className="mt-1 flex items-start gap-1 text-[12px] text-[#475569] sm:text-[13px]">
            <MapPin className="mt-0.5 h-3.5 w-3.5 shrink-0 text-[#0745d9]" strokeWidth={2} aria-hidden />
            <span>
              <span className="font-semibold text-[#0745d9]">{hotel.area}</span>
              <span> · {cityLabel}</span>
              {hotel.searchLocationLabel ? (
                <>
                  <span> · </span>
                  {formatDistanceKm(hotel.distanceFromSearchKm) ? (
                    <span>{formatDistanceKm(hotel.distanceFromSearchKm)} from {hotel.searchLocationLabel}</span>
                  ) : (
                    <span>Near {hotel.searchLocationLabel}</span>
                  )}
                </>
              ) : null}
            </span>
          </p>

          <HotelTagBadgeList tags={hotel.tags} className="mt-2" />

          <p className="mt-2 text-[12px] capitalize text-[#475569]">{amenityLine}</p>

          {hotel.highlights.map((h) => (
            <p key={h} className="mt-1.5 flex items-center gap-1 text-[12px] font-medium text-[#0745d9]">
              <Check className="h-3.5 w-3.5 shrink-0" strokeWidth={2.5} aria-hidden />
              {h}
            </p>
          ))}

          <p className="mt-2 line-clamp-2 text-[12px] leading-relaxed text-[#475569] sm:text-[13px]">
            {hotel.description}{" "}
            <button type="button" className="font-semibold text-[#0745d9] hover:underline">
              Read more
            </button>
          </p>
        </div>

        <div className="relative z-10 flex shrink-0 flex-row items-end justify-between gap-4 border-t border-[#e8eefb] bg-gradient-to-b from-[#f4f7ff] to-white p-3 sm:p-4 lg:w-[220px] lg:flex-col lg:items-stretch lg:justify-start lg:border-l lg:border-t-0 xl:w-[240px]">
          <div className="flex items-start gap-2 lg:justify-end">
            <div className="text-right">
              <div className="flex items-center justify-end gap-2">
                <span className="rounded-lg bg-gradient-to-br from-[#0745d9] to-[#3d6be8] px-2 py-1 text-sm font-extrabold text-white shadow-[0_6px_14px_-6px_rgba(7,69,217,0.7)]">
                  {hotel.rating.toFixed(1)}
                </span>
                <span className="text-left text-[12px] leading-tight text-[#0f172a]">
                  <span className="block font-semibold">{hotel.ratingLabel}</span>
                  <span className="text-[#475569]">{formatInrAmount(hotel.reviewCount)} Reviews</span>
                </span>
              </div>
            </div>
          </div>

          <div className="text-right lg:mt-auto">
            {hotel.originalPrice > hotel.price ? (
              <p className="flex items-center justify-end gap-2 text-[12px] text-[#94a3b8]">
                <span className="rounded-full bg-[#eef3ff] px-2 py-0.5 text-[11px] font-bold text-[#0745d9]">
                  {Math.round(((hotel.originalPrice - hotel.price) / hotel.originalPrice) * 100)}% off
                </span>
                <span className="line-through">₹ {formatInrAmount(hotel.originalPrice)}</span>
              </p>
            ) : null}
            <p className="text-xl font-extrabold tracking-tight text-[#0f172a] sm:text-2xl">
              ₹ {formatInrAmount(hotel.price)}
            </p>
            <p className="mt-0.5 text-[11px] text-[#475569]">
              + ₹{formatInrAmount(hotel.taxes)} taxes &amp; fees / night
            </p>
            <Link
              href={detailHref}
              onClick={(e) => e.stopPropagation()}
              className="relative z-10 mt-3 flex w-full min-w-[120px] items-center justify-center rounded-xl bg-gradient-to-br from-[#0745d9] to-[#3d6be8] px-4 py-3 text-sm font-bold text-white shadow-[0_12px_22px_-12px_rgba(7,69,217,0.8)] transition hover:from-[#0636b0] hover:to-[#0745d9] sm:min-w-[140px]"
            >
              View Room
            </Link>
            <Link
              href="/login"
              onClick={(e) => e.stopPropagation()}
              className="relative z-10 mt-2 inline-flex w-full items-center justify-end gap-1 text-[12px] font-semibold text-[#0745d9] hover:underline"
            >
              Login &amp; Save More
              <Heart className="h-3.5 w-3.5" strokeWidth={2} aria-hidden />
            </Link>
          </div>
        </div>
      </div>
    </article>
  );
}
