import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../auth.dart';
import '../theme.dart';
import '../widgets.dart';
import '../widgets/site_footer.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  String? _loadedFor;
  bool _loading = false;
  List<GuestBookingSummary> _upcoming = const [];
  List<GuestBookingSummary> _past = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = AuthScope.of(context);
    if (!auth.ready) return;
    final key = auth.token ?? '';
    if (_loadedFor == key) return;
    _loadedFor = key;
    _load(auth.token);
  }

  Future<void> _load(String? token) async {
    if (token == null) {
      setState(() {
        _loading = false;
        _upcoming = const [];
        _past = const [];
      });
      return;
    }
    setState(() => _loading = true);
    final data = await getGuestBookings(token);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _upcoming = data?.upcoming ?? const [];
      _past = data?.past ?? const [];
    });
  }

  Future<void> _cancel(GuestBookingSummary row) async {
    final token = AuthScope.read(context).token;
    if (token == null) return;
    final ok = await askConfirm(context, 'Cancel booking?', '${row.reference} · ${row.property.name}', 'Cancel trip');
    if (!ok || !mounted) return;
    try {
      await cancelGuestBooking(token, row.id, reason: 'Cancelled from the Flutter app');
      await _load(token);
    } on ApiException catch (error) {
      if (!mounted) return;
      await showMessage(context, 'Could not cancel', error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    if (!auth.ready || _loading) {
      return const SafeArea(child: LoadingBlock(label: 'Loading trips…'));
    }
    if (auth.token == null) {
      return SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            const PageTitle('My trips'),
            const PageSubtitle('Sign in to see holds and confirmed stays.'),
            const SizedBox(height: 16),
            PrimaryButton(label: 'Sign in', onPressed: () => context.push('/login')),
            const SizedBox(height: 10),
            PrimaryButton(
              label: 'Join KBC Trip',
              variant: ButtonVariant.secondary,
              onPressed: () => context.push('/signup'),
            ),
            const SiteFooter(),
          ],
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          const PageTitle('My trips'),
          const PageSubtitle('Upcoming and past marketplace stays.'),
          const _Section('Upcoming'),
          if (_upcoming.isEmpty) const EmptyBlock(title: 'No upcoming trips'),
          for (final row in _upcoming) _TripCard(row: row, onCancel: () => _cancel(row)),
          const _Section('Past'),
          if (_past.isEmpty) const EmptyBlock(title: 'No past trips'),
          for (final row in _past) _TripCard(row: row, onCancel: () => _cancel(row)),
          const SiteFooter(),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(label, style: const TextStyle(color: AppColors.ink, fontSize: 16, fontWeight: FontWeight.w800)),
    );
  }
}

bool _needsPayment(String status) {
  final value = status.toLowerCase();
  if (value == 'confirmed' || value == 'completed' || value == 'paid' || value == 'cancelled' || value == 'canceled') {
    return false;
  }
  return value == 'held' || value == 'pending' || value.contains('payment') || value == 'unpaid' || value == 'created';
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.row, required this.onCancel});

  final GuestBookingSummary row;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      onTap: () => context.push(
        Uri(path: '/confirmation', queryParameters: {'slug': row.property.slug, 'bookingId': row.id}).toString(),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    row.reference,
                    style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  row.status,
                  style: const TextStyle(color: AppColors.orange, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(row.property.name, style: const TextStyle(color: AppColors.ink, fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(
              '${row.checkIn} → ${row.checkOut} · ${row.roomType}',
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Text(
              formatPrice(row.totalMinor, row.property.currency),
              style: const TextStyle(color: AppColors.ink, fontSize: 15, fontWeight: FontWeight.w800),
            ),
            if (_needsPayment(row.status) && row.property.slug.isNotEmpty) ...[
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Finish payment',
                onPressed: () => context.push(Uri(path: '/pay', queryParameters: {
                  'slug': row.property.slug,
                  'bookingId': row.id,
                  'reference': row.reference,
                  'totalMinor': '${row.totalMinor}',
                }).toString()),
              ),
            ],
            if (row.cancellable) ...[
              const SizedBox(height: 12),
              PrimaryButton(label: 'Cancel', variant: ButtonVariant.danger, onPressed: onCancel),
            ],
          ],
        ),
      ),
    );
  }
}
