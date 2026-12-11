import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key, required this.product});

  final String product;

  static const _copy = {
    'flights': (
      title: 'Flights',
      body: 'Air routes from the KBC Trip website. Hotels and holiday packages are ready to book in the app today.',
      image: 'assets/home/offer-flights.jpg',
    ),
    'trains': (
      title: 'Trains',
      body: 'Rail search from the website. Browse stays and packages while train booking is connected.',
      image: 'assets/home/dest-jaipur.jpg',
    ),
    'cabs': (
      title: 'Cabs',
      body: 'City rides and airport transfers, the same cab desk as the website.',
      image: 'assets/home/cabs.jpg',
    ),
    'activities': (
      title: 'Activities',
      body: 'Things to do around your stay. Packages already include day plans you can enquire about.',
      image: 'assets/home/dest-manali.jpg',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final item = _copy[product] ?? (title: product, body: 'This part of the website is opening in the app next.', image: 'assets/home/hero-mobile.jpg');
    return Scaffold(
      appBar: AppBar(title: Text(item.title)),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(item.image, height: 180, width: double.infinity, fit: BoxFit.cover, gaplessPlayback: true),
          ),
          const SizedBox(height: 18),
          PageTitle(item.title),
          const SizedBox(height: 8),
          Text(item.body, style: const TextStyle(color: AppColors.muted, fontSize: 15, height: 1.45)),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Browse hotels', onPressed: () => context.go('/hotels')),
          const SizedBox(height: 10),
          PrimaryButton(label: 'Browse packages', variant: ButtonVariant.secondary, onPressed: () => context.go('/packages')),
        ],
      ),
    );
  }
}
