import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets.dart';

class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.product});

  final String product;

  static const _copy = {
    'flights': (title: 'Flights', body: 'Air inventory is next. Stays are live today.'),
    'trains': (title: 'Trains', body: 'Rail search is coming. Hotels are ready to book now.'),
    'buses': (title: 'Buses', body: 'Coach tickets land soon. Browse stays in the meantime.'),
    'cabs': (title: 'Cabs', body: 'Airport and city cabs are on the roadmap.'),
    'packages': (title: 'Packages', body: 'Bundled itineraries are next after hotels.'),
  };

  @override
  Widget build(BuildContext context) {
    final item = _copy[product];
    final title = item?.title ?? product;
    final body = item?.body ?? 'This part of KBC Trip is not live in the app yet.';
    return Scaffold(
      appBar: AppBar(title: const Text('Coming soon')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          const Text(
            'COMING SOON',
            style: TextStyle(color: AppColors.orange, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2),
          ),
          const SizedBox(height: 8),
          PageTitle(title),
          PageSubtitle(body),
          const SizedBox(height: 32),
          PrimaryButton(label: 'Browse stays', onPressed: () => context.go('/hotels')),
        ],
      ),
    );
  }
}
