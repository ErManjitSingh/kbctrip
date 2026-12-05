"use client";

import { useEffect, useRef, useState } from "react";
import { usePathname } from "next/navigation";
import { ArrowUp, Headset, Send, X } from "lucide-react";
import { SITE } from "@/lib/constants";
import { cn } from "@/lib/utils";

const WHATSAPP = `https://wa.me/${SITE.whatsappPhoneDigits}?text=${encodeURIComponent("Hi! I need help planning a trip.")}`;

type ChatLink = { label: string; href: string; external?: boolean };
type ChatMessage = { from: "bot" | "user"; text: string; links?: ChatLink[] };
type Reply = { text: string; links?: ChatLink[] };

const SUGGESTIONS = [
  { tag: "Packages", question: "Show me holiday packages" },
  { tag: "Hotels", question: "Find a hotel in Manali" },
  { tag: "Cabs", question: "I need a cab quote" },
  { tag: "Help", question: "I want to talk to someone" },
];

const DESTINATIONS: { name: string; slug: string; keys: string[] }[] = [
  { name: "Manali", slug: "manali", keys: ["manali"] },
  { name: "Shimla", slug: "shimla", keys: ["shimla", "shimal"] },
  { name: "Dharamshala", slug: "dharamshala", keys: ["dharamshala", "mcleodganj", "dalhousie"] },
  { name: "Kashmir", slug: "srinagar", keys: ["kashmir", "srinagar", "gulmarg", "pahalgam"] },
  { name: "Goa", slug: "goa", keys: ["goa"] },
  { name: "Kerala", slug: "kerala", keys: ["kerala", "munnar", "alleppey"] },
  { name: "Rajasthan", slug: "jaipur", keys: ["rajasthan", "jaipur", "udaipur", "jodhpur"] },
  { name: "Leh Ladakh", slug: "leh", keys: ["ladakh", "leh"] },
  { name: "Sikkim", slug: "gangtok", keys: ["sikkim", "gangtok"] },
  { name: "Dubai", slug: "dubai", keys: ["dubai"] },
  { name: "Thailand", slug: "bangkok", keys: ["thailand", "bangkok", "phuket"] },
];

const PHONE_LINK: ChatLink = { label: `Call ${SITE.phone}`, href: `tel:+${SITE.whatsappPhoneDigits}`, external: true };
const WA_LINK: ChatLink = { label: "Chat on WhatsApp", href: WHATSAPP, external: true };

function replyFor(input: string): Reply {
  const lower = input.toLowerCase();
  const has = (...keys: string[]) => keys.some((key) => lower.includes(key));
  const place = DESTINATIONS.find((d) => d.keys.some((k) => lower.includes(k)));

  if (place) {
    const links: ChatLink[] = [{ label: `${place.name} packages`, href: `/packages?q=${encodeURIComponent(place.name)}` }];
    if (!has("package", "tour") || has("hotel", "stay")) links.push({ label: `Hotels in ${place.name}`, href: `/hotel/${place.slug}` });
    if (has("cab", "taxi", "car")) links.push({ label: "Get a cab quote", href: "/cabs" });
    return { text: `Here is what you can book for ${place.name}. Pick a package for a full plan, or a hotel if you only need a stay.`, links };
  }
  if (has("cancel", "refund")) {
    return { text: "Cancellation rules depend on the stay or package, and your quote shows what is refundable before you pay. For a booking you already made, message us.", links: [{ label: "Cancellation policy", href: "/cancellation" }, WA_LINK] };
  }
  if (has("talk", "someone", "human", "agent", "expert", "call", "support", "help")) {
    return { text: "The travel desk is happy to help, on call or WhatsApp.", links: [PHONE_LINK, WA_LINK] };
  }
  if (has("cab", "taxi", "quote", "airport", "transfer")) {
    return { text: "Open Cabs, add pickup and drop, and send one request. Approved partners reply with quotes you can compare.", links: [{ label: "Get cab quotes", href: "/cabs" }] };
  }
  if (has("hotel", "stay", "room", "resort")) {
    return { text: "Search Hotels, pick your city and dates, then choose a stay. Tell me a city and I will take you straight to it.", links: [{ label: "Search hotels", href: "/hotels" }] };
  }
  if (has("price", "cheap", "budget", "save", "offer", "deal", "discount")) {
    return { text: "Use the price filter on the packages page to match your budget, and check the current offers. If you want a person to check a fare, call us.", links: [{ label: "Browse packages", href: "/packages" }, { label: "See offers", href: "/offers" }, PHONE_LINK] };
  }
  if (has("package", "holiday", "tour", "trip", "honeymoon", "family", "plan")) {
    return { text: "Popular trips include Manali, Shimla, Kashmir, Goa, Kerala and Dubai. Tell me a destination and I will show matching packages.", links: [{ label: "Browse all packages", href: "/packages" }] };
  }
  if (has("book", "booking", "pay", "how")) {
    return { text: "Search a destination, open a package or hotel, choose dates and guests, then pay on the booking page. Cabs are booked after you accept a quote.", links: [{ label: "Manage my booking", href: "/account/bookings" }] };
  }
  if (has("hi", "hello", "hey", "namaste")) {
    return { text: "Hi. Tell me a city, a hotel, or a cab route and I will point you to the right page." };
  }
  return { text: "I can help with packages, hotels and cabs. Try a destination such as Manali or Goa, or reach the travel desk directly.", links: [{ label: "Browse packages", href: "/packages" }, WA_LINK] };
}

function AssistantFace({ className }: { className?: string }) {
  return (
    <svg viewBox="0 0 64 64" role="img" aria-hidden className={cn("kbc-bot h-14 w-14", className)}>
      <defs>
        <linearGradient id="kbcBotHead" x1="10" y1="12" x2="54" y2="58" gradientUnits="userSpaceOnUse">
          <stop offset="0" stopColor="#6f93f5" />
          <stop offset="0.55" stopColor="#0745d9" />
          <stop offset="1" stopColor="#0636b0" />
        </linearGradient>
        <linearGradient id="kbcBotScreen" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#0b2a8a" />
          <stop offset="1" stopColor="#061a5c" />
        </linearGradient>
      </defs>
      <ellipse className="kbc-bot-shadow" cx="32" cy="60" rx="14" ry="2.6" fill="#0745d9" opacity="0.28" />
      <g className="kbc-bot-float">
        <line x1="32" y1="9" x2="32" y2="15" stroke="#0745d9" strokeWidth="2.4" strokeLinecap="round" />
        <circle className="kbc-bot-ping" cx="32" cy="7" r="4" fill="#7dd3fc" opacity="0.5" />
        <circle className="kbc-bot-dot" cx="32" cy="7" r="3" fill="#7dd3fc" stroke="#fff" strokeWidth="1.2" />
        <rect x="4.5" y="29" width="6" height="12" rx="3" fill="#0636b0" />
        <rect x="53.5" y="29" width="6" height="12" rx="3" fill="#0636b0" />
        <rect x="8" y="14" width="48" height="42" rx="17" fill="url(#kbcBotHead)" />
        <path d="M17 19c4-3 9-4 14-4" stroke="#fff" strokeOpacity="0.45" strokeWidth="2.4" strokeLinecap="round" fill="none" />
        <rect x="14" y="22" width="36" height="27" rx="12" fill="url(#kbcBotScreen)" />
        <g className="kbc-bot-eyes">
          <ellipse className="kbc-bot-eye" cx="25" cy="34" rx="4" ry="5" fill="#9fe6ff" />
          <ellipse className="kbc-bot-eye" cx="39" cy="34" rx="4" ry="5" fill="#9fe6ff" />
          <circle cx="26.2" cy="32.2" r="1.3" fill="#fff" />
          <circle cx="40.2" cy="32.2" r="1.3" fill="#fff" />
        </g>
        <path className="kbc-bot-smile" d="M26 42c2.2 2.6 9.8 2.6 12 0" stroke="#9fe6ff" strokeWidth="2.2" strokeLinecap="round" fill="none" />
        <circle cx="19.5" cy="41" r="2.4" fill="#ff8fb1" opacity="0.55" />
        <circle cx="44.5" cy="41" r="2.4" fill="#ff8fb1" opacity="0.55" />
      </g>
    </svg>
  );
}

export function RightFloatingRail() {
  const pathname = usePathname();
  const [chatOpen, setChatOpen] = useState(false);
  const [serviceOpen, setServiceOpen] = useState(false);
  const [showTop, setShowTop] = useState(false);
  const [input, setInput] = useState("");
  const [typing, setTyping] = useState(false);
  const [messages, setMessages] = useState<ChatMessage[]>([
    { from: "bot", text: "I'm your travel assistant. I can help you plan a trip, look at packages, and book stays or cabs. Ask anything, or try a question below." },
  ]);
  const bottomRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const onScroll = () => setShowTop(window.scrollY > 240);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: "smooth", block: "end" });
  }, [messages, typing, chatOpen]);

  if (pathname.startsWith("/cabs/partner")) return null;

  const ask = (text: string) => {
    const trimmed = text.trim();
    if (!trimmed || typing) return;
    setMessages((current) => [...current, { from: "user", text: trimmed }]);
    setInput("");
    setTyping(true);
    const reply = replyFor(trimmed);
    window.setTimeout(() => {
      setMessages((current) => [...current, { from: "bot", ...reply }]);
      setTyping(false);
    }, 650);
  };

  return (
    <>
      {chatOpen ? (
        <div className="fixed inset-0 z-[80] bg-slate-900/35 backdrop-blur-[1px]" onClick={() => setChatOpen(false)} />
      ) : null}

      {chatOpen ? (
        <section
          className="fixed inset-y-0 right-0 z-[90] flex w-full max-w-[440px] flex-col overflow-hidden bg-white shadow-[-16px_0_40px_rgba(7,40,120,0.28)] sm:rounded-l-3xl"
          role="dialog"
          aria-label="Travel assistant"
        >
          <header className="relative flex items-center gap-3 bg-gradient-to-br from-[#0636b0] via-[#0745d9] to-[#3d6be8] px-4 py-4 text-white">
            <span className="grid h-11 w-11 shrink-0 place-items-center rounded-full bg-white/95 shadow-[0_6px_16px_-6px_rgba(0,0,0,0.4)]">
              <AssistantFace className="h-9 w-9" />
            </span>
            <div className="min-w-0 flex-1">
              <p className="text-[17px] font-extrabold leading-tight">KBC Assistant</p>
              <p className="mt-0.5 flex items-center gap-1.5 text-[12px] text-white/85">
                <span className="h-2 w-2 rounded-full bg-[#7dd3fc]" aria-hidden /> Online · replies instantly
              </p>
            </div>
            <button type="button" onClick={() => setChatOpen(false)} className="grid h-9 w-9 place-items-center rounded-full text-white/90 hover:bg-white/15" aria-label="Close chat">
              <X className="h-5 w-5" />
            </button>
          </header>
          <div className="flex-1 space-y-3 overflow-y-auto bg-[#f4f7ff] px-4 py-5">
            <div className="max-w-[88%] rounded-2xl rounded-tl-md bg-white px-4 py-3 text-[14px] leading-6 text-[#0f172a] shadow-[0_6px_18px_-12px_rgba(7,69,217,0.35)]">
              <p className="font-bold text-[#0745d9]">Hi there!</p>
              <p className="mt-1">Tell me where you want to go and I will find packages, stays or a cab for you.</p>
            </div>
            {messages.length === 1 ? (
              <div className="flex flex-wrap gap-2 pt-1">
                {SUGGESTIONS.map((item) => (
                  <button
                    key={item.question}
                    type="button"
                    onClick={() => ask(item.question)}
                    className="rounded-full border border-[#c5d4ff] bg-white px-3.5 py-2 text-left text-[13px] font-semibold text-[#0745d9] transition hover:border-[#0745d9] hover:bg-[#eef3ff]"
                  >
                    {item.question}
                  </button>
                ))}
              </div>
            ) : null}
            {messages.slice(1).map((message, index) => (
              <div key={`${message.from}-${index}`} className={cn("flex flex-col gap-2", message.from === "user" ? "items-end" : "items-start")}>
                <p
                  className={cn(
                    "max-w-[88%] px-4 py-2.5 text-[14px] leading-6",
                    message.from === "user"
                      ? "rounded-2xl rounded-br-md bg-gradient-to-br from-[#0745d9] to-[#3d6be8] text-white shadow-[0_8px_18px_-10px_rgba(7,69,217,0.7)]"
                      : "rounded-2xl rounded-tl-md bg-white text-[#0f172a] shadow-[0_6px_18px_-12px_rgba(7,69,217,0.35)]",
                  )}
                >
                  {message.text}
                </p>
                {message.links?.length ? (
                  <div className="flex max-w-[92%] flex-wrap gap-2">
                    {message.links.map((link) => (
                      <a
                        key={link.href + link.label}
                        href={link.href}
                        {...(link.external ? { target: link.href.startsWith("http") ? "_blank" : undefined, rel: "noopener noreferrer" } : {})}
                        className="inline-flex items-center gap-1.5 rounded-full bg-[#0745d9] px-3.5 py-2 text-[13px] font-bold text-white shadow-[0_8px_16px_-10px_rgba(7,69,217,0.8)] transition hover:bg-[#0636b0]"
                      >
                        {link.label}
                        <span aria-hidden>→</span>
                      </a>
                    ))}
                  </div>
                ) : null}
              </div>
            ))}
            {typing ? (
              <div className="flex w-fit items-center gap-1 rounded-2xl rounded-tl-md bg-white px-4 py-3 shadow-[0_6px_18px_-12px_rgba(7,69,217,0.35)]" aria-label="Assistant is typing">
                {[0, 1, 2].map((dot) => (
                  <span key={dot} className="h-2 w-2 animate-bounce rounded-full bg-[#3d6be8]" style={{ animationDelay: `${dot * 120}ms` }} />
                ))}
              </div>
            ) : null}
            <div ref={bottomRef} />
          </div>
          <form
            className="border-t border-[#e3e9f7] bg-white p-3"
            onSubmit={(event) => {
              event.preventDefault();
              ask(input);
            }}
          >
            <div className="flex items-center gap-2 rounded-full border border-[#c5d4ff] bg-[#f4f7ff] py-1.5 pl-4 pr-1.5 focus-within:border-[#0745d9] focus-within:bg-white">
              <input
                value={input}
                onChange={(event) => setInput(event.target.value)}
                placeholder="Try “hotels in Manali”"
                className="min-w-0 flex-1 bg-transparent text-[14px] text-[#0f172a] outline-none placeholder:text-slate-400"
              />
              <button type="submit" disabled={!input.trim() || typing} className="grid h-9 w-9 place-items-center rounded-full bg-[#0745d9] text-white transition hover:bg-[#0636b0] disabled:bg-[#c5d4ff]" aria-label="Send message">
                <Send className="h-4 w-4" />
              </button>
            </div>
          </form>
        </section>
      ) : null}

      <div className="fixed bottom-3 right-2 z-40 flex flex-col items-end gap-3 sm:bottom-6 sm:right-3 lg:bottom-8 lg:z-[70]">
        {serviceOpen ? (
          <div className="w-[280px] rounded-2xl border border-slate-200 bg-white p-4 shadow-[0_12px_32px_rgba(15,41,77,0.16)]">
            <div className="flex items-start justify-between gap-3">
              <div>
                <p className="text-[15px] font-bold text-[#0f294d]">Service Chat</p>
                <p className="mt-1 text-[13px] leading-5 text-slate-500">Message the travel desk, or call us.</p>
              </div>
              <button type="button" onClick={() => setServiceOpen(false)} className="text-slate-400 hover:text-slate-700" aria-label="Close service chat">
                <X className="h-4 w-4" />
              </button>
            </div>
            <a href={WHATSAPP} target="_blank" rel="noopener noreferrer" className="mt-3 flex h-10 items-center justify-center rounded-lg bg-[#0745d9] text-[14px] font-semibold text-white">
              Chat on WhatsApp
            </a>
            <a href={`tel:+${SITE.whatsappPhoneDigits}`} className="mt-2 flex h-10 items-center justify-center rounded-lg border border-slate-200 text-[14px] font-semibold text-[#0f294d]">
              Call {SITE.phone}
            </a>
          </div>
        ) : null}

        {showTop ? (
          <button
            type="button"
            onClick={() => window.scrollTo({ top: 0, behavior: "smooth" })}
            className="grid h-12 w-12 place-items-center rounded-full bg-white text-[#0f294d] shadow-[0_6px_18px_rgba(15,41,77,0.16)]"
            aria-label="Back to top"
          >
            <ArrowUp className="h-5 w-5" />
          </button>
        ) : null}

        <button
          type="button"
          onClick={() => {
            setChatOpen(true);
            setServiceOpen(false);
          }}
          className="relative"
          aria-label="Hi! I'm here. Chat with me now!"
        >
          {!chatOpen ? (
            <span className="absolute right-[62px] top-3 hidden whitespace-nowrap rounded-md bg-[#4b5568] px-3 py-2 text-[13px] font-medium text-white shadow-sm sm:block">
              Hi! I&apos;m here.
            </span>
          ) : null}
          <span className="relative grid h-14 w-14 place-items-center">
            <AssistantFace />
            <span className="absolute -bottom-1 rounded-full bg-[#0636b0] px-1.5 py-0.5 text-[8px] font-black tracking-wide text-white">
              AI
            </span>
          </span>
        </button>

        <button
          type="button"
          onClick={() => setServiceOpen((open) => !open)}
          className="grid h-[52px] w-[52px] place-items-center rounded-full bg-white text-[#0f294d] shadow-[0_6px_18px_rgba(15,41,77,0.16)]"
          aria-label="Service Chat"
          aria-expanded={serviceOpen}
        >
          <Headset className="h-6 w-6" strokeWidth={1.8} />
        </button>
      </div>
    </>
  );
}
