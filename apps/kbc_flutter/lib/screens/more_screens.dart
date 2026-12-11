import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets.dart';
import '../widgets/site_footer.dart';

class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const offers = [
      ('Goa hotels · 35% off', 'Selected Goa stays', '/hotels?city=Goa', 'assets/home/offer-goa.jpg'),
      ('Holiday packages · 25% off', 'Packages you can book now', '/packages', 'assets/home/offer-flights.jpg'),
      ('Weekend stays · up to 20% off', 'Selected hotels this weekend', '/hotels?offers=true', 'assets/home/offer-weekend.jpg'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Offers')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const PageTitle('Offers'),
          const PageSubtitle('The same deals as the website banner.'),
          const SizedBox(height: 14),
          for (final offer in offers)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.go(offer.$3),
                  child: Stack(
                    children: [
                      Image.asset(offer.$4, height: 150, width: double.infinity, fit: BoxFit.cover),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: const Color(0x990F294D)),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(offer.$1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                                Text(offer.$2, style: const TextStyle(color: Colors.white70)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SiteFooter(),
        ],
      ),
    );
  }
}

class CatalogProductScreen extends StatelessWidget {
  const CatalogProductScreen({super.key, required this.product});

  final String product;

  static const _copy = {
    'flights': (
      kicker: 'Air inventory',
      title: 'Flights that sit next to your stay.',
      body: 'Same search, same itinerary. Live fares land here after hotel booking is locked in.',
      image: 'assets/home/offer-flights.jpg',
    ),
    'buses': (
      kicker: 'Coach inventory',
      title: 'Overnight coaches, same trip ticket.',
      body: 'City-to-city buses will book into My trips the moment hotel holds are proven.',
      image: 'assets/home/dest-manali.jpg',
    ),
    'activities': (
      kicker: 'Things to do',
      title: 'Activities around the stay.',
      body: 'Day plans already live inside holiday packages. Open a package to see the itinerary.',
      image: 'assets/home/dest-kashmir.jpg',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final item = _copy[product] ?? (
      kicker: 'KBC Trip',
      title: product,
      body: 'This section of the website is not open for booking yet.',
      image: 'assets/home/hero-mobile.jpg',
    );
    return Scaffold(
      appBar: AppBar(title: Text(item.kicker)),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(item.image, height: 190, width: double.infinity, fit: BoxFit.cover),
          ),
          const SizedBox(height: 16),
          Text(item.kicker.toUpperCase(), style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w800, letterSpacing: 1)),
          const SizedBox(height: 8),
          PageTitle(item.title),
          const SizedBox(height: 8),
          Text(item.body, style: const TextStyle(color: AppColors.muted, height: 1.45)),
          const SizedBox(height: 18),
          PrimaryButton(label: 'Browse hotels', onPressed: () => context.go('/hotels')),
          const SizedBox(height: 10),
          PrimaryButton(label: 'Browse packages', variant: ButtonVariant.secondary, onPressed: () => context.go('/packages')),
          const SiteFooter(),
        ],
      ),
    );
  }
}
