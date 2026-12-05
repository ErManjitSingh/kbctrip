/** Official Indian Railways pages. KBC Trip has no train data API: search, PNR and live status hand off here. */
export const IRCTC_BOOK_URL = 'https://www.irctc.co.in/nget/train-search';
export const PNR_STATUS_URL = 'https://www.indianrail.gov.in/enquiry/PNR/PnrEnquiry.html?locale=en';
export const NTES_LIVE_URL = 'https://enquiry.indianrail.gov.in/mntes/';

export function formatIsoToDisplay(iso: string): string {
  if (!iso) return '';
  const d = new Date(`${iso}T00:00:00`);
  if (Number.isNaN(d.getTime())) return iso;
  return d.toLocaleDateString('en-IN', {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
    weekday: 'short',
  });
}
