import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class SiteContact {
  static const phone = '+91 98100 23449';
  static const phoneUri = 'tel:+919810023449';
  static const email = 'hello@kbctrip.com';
  static const emailUri = 'mailto:hello@kbctrip.com';
  static const address = 'New Delhi, Delhi';
  static const blurb = 'Verified stays across India. Hotels, packages, and cabs in one account.';
}

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 28),
      color: const Color(0xFF0E0D12),
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('K', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          const Text(SiteContact.blurb, style: TextStyle(color: Color(0xFF9E99A4), height: 1.5)),
          const SizedBox(height: 12),
          _MailLink(label: SiteContact.phone, uri: SiteContact.phoneUri),
          _MailLink(label: SiteContact.email, uri: SiteContact.emailUri),
          const SizedBox(height: 6),
          const Text(SiteContact.address, style: TextStyle(color: Color(0xFF9E99A4), fontSize: 13)),
          const SizedBox(height: 22),
          const _FooterColumn(title: 'Travel', links: [
            ('Stays', '/hotels'),
            ('Flights', '/flights'),
            ('Trains', '/trains'),
            ('Buses', '/buses'),
            ('Packages', '/packages'),
          ]),
          const _FooterColumn(title: 'Company', links: [
            ('About', '/about'),
            ('Offers', '/offers'),
            ('Careers', '/careers'),
            ('Contact', '/contact'),
          ]),
          const _FooterColumn(title: 'Support', links: [
            ('Help centre', '/help'),
            ('Manage booking', '/trips'),
            ('Cancellations', '/cancellation'),
            ('Safety', '/safety'),
          ]),
          const _FooterColumn(title: 'Account', links: [
            ('Sign in', '/login'),
            ('Join KBC Trip', '/signup'),
            ('My account', '/account'),
            ('My trips', '/trips'),
          ]),
          const Divider(color: Color(0x14FFFFFF), height: 32),
          Text('© ${DateTime.now().year} KBC Trip', style: const TextStyle(color: Color(0xFF6F6A74), fontSize: 12)),
          const SizedBox(height: 10),
          const Wrap(
            spacing: 16,
            children: [
              _FooterLink('Terms', '/terms'),
              _FooterLink('Privacy', '/privacy'),
              _FooterLink('Cookies', '/cookies'),
            ],
          ),
          const SizedBox(height: 10),
          const Text('India · INR', style: TextStyle(color: Color(0xFF9E99A4), fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6)),
        ],
      ),
    );
  }
}

class _MailLink extends StatelessWidget {
  const _MailLink({required this.label, required this.uri});

  final String label;
  final String uri;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => launchUrl(Uri.parse(uri)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  const _FooterColumn({required this.title, required this.links});

  final String title;
  final List<(String, String)> links;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(), style: const TextStyle(color: Color(0xFF6F6A74), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.4)),
          const SizedBox(height: 8),
          for (final link in links) _FooterLink(link.$1, link.$2),
        ],
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink(this.label, this.href);

  final String label;
  final String href;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (href == '/hotels' || href == '/packages' || href == '/trips' || href == '/account') {
          context.go(href);
        } else {
          context.push(href);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Text(label, style: const TextStyle(color: Color(0xFFC9C4CD), fontSize: 14)),
      ),
    );
  }
}
