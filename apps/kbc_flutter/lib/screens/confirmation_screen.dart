import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../auth.dart';
import '../theme.dart';
import '../widgets.dart';

class ConfirmationScreen extends StatefulWidget {
  const ConfirmationScreen({super.key, required this.slug, required this.bookingId});

  final String slug;
  final String bookingId;

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen> {
  bool _loading = true;
  bool _started = false;
  BookingView? _booking;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  Future<void> _load() async {
    final token = AuthScope.read(context).token;
    final guestView = token == null ? null : await getGuestBooking(token, widget.bookingId);
    final publicView = await getBooking(widget.slug, widget.bookingId);
    if (!mounted) return;
    setState(() {
      _booking = guestView ?? publicView;
      _loading = false;
    });
  }

  Future<void> _cancel() async {
    final booking = _booking;
    final token = AuthScope.read(context).token;
    if (booking == null) return;
    if (token == null) {
      await showMessage(context, 'Sign in required', 'Sign in to cancel from your account.');
      return;
    }
    final ok = await askConfirm(context, 'Cancel this trip?', booking.reference, 'Cancel');
    if (!ok || !mounted) return;
    try {
      await cancelGuestBooking(token, booking.id);
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      await showMessage(context, 'Cancel failed', error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = _booking;
    return Scaffold(
      appBar: AppBar(title: const Text('Confirmed'), automaticallyImplyLeading: false),
      body: _loading
          ? const LoadingBlock(label: 'Loading ticket…')
          : booking == null
          ? const EmptyBlock(title: 'Booking not found')
          : ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: const Color(0xFFECFDF3), borderRadius: BorderRadius.circular(999)),
                    child: Text(
                      booking.status.toUpperCase(),
                      style: const TextStyle(color: AppColors.ok, fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const PageTitle("You're booked"),
                PageSubtitle(booking.reference),
                const SizedBox(height: 8),
                _Panel(label: 'Stay', value: booking.property?.name ?? 'Stay', meta: booking.roomType),
                _Panel(label: 'Dates', value: '${booking.checkIn} → ${booking.checkOut}', meta: booking.guestName),
                _Panel(label: 'Total', value: formatPrice(booking.totalMinor, booking.property?.currency ?? 'INR')),
                const SizedBox(height: 8),
                PrimaryButton(label: 'Browse more stays', onPressed: () => context.go('/hotels')),
                const SizedBox(height: 10),
                PrimaryButton(label: 'My trips', variant: ButtonVariant.secondary, onPressed: () => context.go('/trips')),
                if (booking.cancellable) ...[
                  const SizedBox(height: 10),
                  PrimaryButton(label: 'Cancel booking', variant: ButtonVariant.danger, onPressed: _cancel),
                ],
              ],
            ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.label, required this.value, this.meta});

  final String label;
  final String value;
  final String? meta;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6),
          ),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: AppColors.ink, fontSize: 16, fontWeight: FontWeight.w700)),
          if (meta != null && meta!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(meta!, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ],
        ],
      ),
    );
  }
}
