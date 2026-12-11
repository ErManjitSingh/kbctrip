import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../theme.dart';
import '../widgets.dart';

class PayScreen extends StatefulWidget {
  const PayScreen({
    super.key,
    required this.slug,
    required this.bookingId,
    required this.reference,
    required this.totalMinor,
    required this.holdExpiresAt,
  });

  final String slug;
  final String bookingId;
  final String? reference;
  final int? totalMinor;
  final String? holdExpiresAt;

  @override
  State<PayScreen> createState() => _PayScreenState();
}

class _PayScreenState extends State<PayScreen> {
  BookingView? _booking;
  var _loading = true;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final booking = await getBooking(widget.slug, widget.bookingId);
    if (!mounted) return;
    setState(() {
      _booking = booking;
      _loading = false;
    });
  }

  Future<void> _pay() async {
    setState(() => _busy = true);
    try {
      final session = await createPayOrder(widget.slug, widget.bookingId);
      if (!mounted) return;
      if (session.alreadyConfirmed) {
        _openConfirmation();
        return;
      }
      final orderId = session.orderId ?? '';
      final live = !session.mock && orderId.isNotEmpty && (session.keyId ?? '').isNotEmpty && !orderId.startsWith('order_mock_');
      if (live) {
        setState(() => _busy = false);
        await showMessage(
          context,
          'Razorpay',
          'This stay has a live payment order. Finish it on the website checkout. Mock mode confirms here without a charge.',
        );
        return;
      }
      if (orderId.startsWith('order_mock_')) {
        await verifyPayOrder(
          widget.slug,
          bookingId: widget.bookingId,
          razorpayOrderId: orderId,
          razorpayPaymentId: 'pay_mock_${DateTime.now().millisecondsSinceEpoch}',
          razorpaySignature: 'mock_signature',
        );
      } else {
        await confirmBooking(widget.slug, widget.bookingId);
      }
      if (!mounted) return;
      _openConfirmation();
    } on ApiException catch (error) {
      if (!mounted) return;
      await showMessage(context, 'Payment failed', error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openConfirmation() {
    context.replace(
      Uri(path: '/confirmation', queryParameters: {'slug': widget.slug, 'bookingId': widget.bookingId}).toString(),
    );
  }

  String _expiryLabel() {
    final raw = widget.holdExpiresAt;
    if (raw == null || raw.isEmpty) return 'soon';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return 'soon';
    final local = parsed.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final total = _booking?.totalMinor ?? widget.totalMinor;
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: _loading
          ? const LoadingBlock(label: 'Loading folio…')
          : ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                const PageTitle('Payment'),
                PageSubtitle('${_booking?.reference ?? widget.reference ?? ''} · hold expires ${_expiryLabel()}'),
                const SizedBox(height: 16),
                Text(
                  formatPrice(total, _booking?.property?.currency ?? 'INR'),
                  style: const TextStyle(color: AppColors.ink, fontSize: 28, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Same payment rule as the website. If Razorpay keys are missing, the stay is confirmed without a charge. A live order is verified with the booking server.',
                  style: TextStyle(color: AppColors.muted, height: 1.4),
                ),
                const SizedBox(height: 16),
                PrimaryButton(label: _busy ? 'Confirming…' : 'Pay and confirm', onPressed: _busy ? null : _pay),
              ],
            ),
    );
  }
}
