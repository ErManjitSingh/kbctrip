import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme.dart';
import '../widgets.dart';
import '../widgets/site_footer.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key, required this.page});

  final String page;

  @override
  Widget build(BuildContext context) {
    final copy = _pages[page] ?? (title: 'KBC Trip', body: SiteContact.blurb);
    return Scaffold(
      appBar: AppBar(title: Text(copy.title)),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          PageTitle(copy.title),
          const SizedBox(height: 8),
          Text(copy.body, style: const TextStyle(color: AppColors.muted, height: 1.5, fontSize: 15)),
          const SizedBox(height: 18),
          Text(SiteContact.phone, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800)),
          Text(SiteContact.email, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700)),
          Text(SiteContact.address, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 16),
          PrimaryButton(label: 'Call', onPressed: () => launchUrl(Uri.parse(SiteContact.phoneUri))),
          const SizedBox(height: 10),
          PrimaryButton(label: 'Email', variant: ButtonVariant.secondary, onPressed: () => launchUrl(Uri.parse(SiteContact.emailUri))),
          if (page == 'help' || page == 'cancellation') ...[
            const SizedBox(height: 10),
            PrimaryButton(label: 'My trips', variant: ButtonVariant.ghost, onPressed: () => context.go('/trips')),
          ],
          const SiteFooter(),
        ],
      ),
    );
  }
}

const _pages = {
  'about': (
    title: 'About',
    body: 'Verified stays across India. Hotels, packages, and cabs sit in one guest account, with trains, offers, and trip support beside them.',
  ),
  'careers': (
    title: 'Careers',
    body: 'Write to the KBC Trip desk if you want to work with the team. Use the phone or email below.',
  ),
  'contact': (
    title: 'Contact',
    body: 'The same desk shown in the website footer. Call, email, or write to the New Delhi office.',
  ),
  'help': (
    title: 'Help centre',
    body: 'Hotel bookings live in My trips. Train PNR and the live board are under Trains. Cab quotes are under Cabs. For anything else, call or email the desk.',
  ),
  'cancellation': (
    title: 'Cancellations',
    body: 'Open My trips to cancel a hotel hold that is still cancellable. Open a cab quote to cancel a request before you pay.',
  ),
  'safety': (
    title: 'Safety',
    body: 'Stays on KBC Trip are listed as verified stays. Pay only on the booking screen for that trip, and keep the confirmation reference.',
  ),
  'terms': (
    title: 'Terms',
    body: 'A booking is the stay, package, train check, or cab quote you confirm in the app. The price and dates on that screen are the ones that apply. Hotel operations stay in the admin console.',
  ),
  'privacy': (
    title: 'Privacy',
    body: 'The guest account stores the name, email, and phone you enter, plus the trips and cab quotes tied to that login. Sign out from Account when you are done on a shared phone.',
  ),
  'cookies': (
    title: 'Cookies',
    body: 'The app keeps your sign-in on this phone so My trips and cab quotes stay available. It does not use a website cookie banner.',
  ),
};
