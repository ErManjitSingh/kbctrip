import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../auth.dart';
import '../stay.dart';
import '../theme.dart';
import '../widgets.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.slug,
    required this.stay,
    required this.roomTypeId,
    required this.ratePlanId,
    required this.roomName,
    required this.totalMinor,
  });

  final String slug;
  final StayQuery stay;
  final String roomTypeId;
  final String ratePlanId;
  final String roomName;
  final int? totalMinor;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  var _prefilled = false;
  var _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    final guest = AuthScope.of(context).guest;
    if (guest == null) return;
    _prefilled = true;
    final parts = guest.name.trim().split(RegExp(r'\s+'));
    _first.text = parts.isEmpty ? '' : parts.first;
    _last.text = parts.length < 2 ? '' : parts.skip(1).join(' ');
    _email.text = guest.email;
    _phone.text = guest.phone ?? '';
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _hold() async {
    if (_first.text.trim().isEmpty || _email.text.trim().isEmpty) {
      await showMessage(context, 'Missing details', 'First name and email are required.');
      return;
    }
    setState(() => _busy = true);
    try {
      final token = AuthScope.read(context).token;
      final result = await createHold(
        widget.slug,
        {
          'roomTypeId': widget.roomTypeId,
          'ratePlanId': widget.ratePlanId,
          'checkIn': widget.stay.checkIn,
          'checkOut': widget.stay.checkOut,
          'adults': widget.stay.adults,
          'children': widget.stay.children,
          'firstName': _first.text.trim(),
          if (_last.text.trim().isNotEmpty) 'lastName': _last.text.trim(),
          'email': _email.text.trim(),
          if (_phone.text.trim().isNotEmpty) 'phone': _phone.text.trim(),
        },
        token: token,
      );
      if (!mounted) return;
      context.replace(
        Uri(
          path: '/pay',
          queryParameters: {
            'slug': widget.slug,
            'bookingId': result.bookingId,
            'reference': result.reference,
            'totalMinor': '${result.totalMinor}',
            'holdExpiresAt': result.holdExpiresAt,
          },
        ).toString(),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      await showMessage(context, 'Hold failed', error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Guest details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          const PageTitle('Guest details'),
          PageSubtitle(
            '${widget.roomName.isEmpty ? 'Room' : widget.roomName} · ${formatStayDay(widget.stay.checkIn)} → ${formatStayDay(widget.stay.checkOut)}',
          ),
          const SizedBox(height: 16),
          Text(
            formatPrice(widget.totalMinor),
            style: const TextStyle(color: AppColors.ink, fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 20),
          LabeledField(label: 'First name', controller: _first, textCapitalization: TextCapitalization.words),
          LabeledField(label: 'Last name', controller: _last, textCapitalization: TextCapitalization.words),
          LabeledField(label: 'Email', controller: _email, keyboardType: TextInputType.emailAddress),
          LabeledField(label: 'Phone', controller: _phone, keyboardType: TextInputType.phone),
          PrimaryButton(label: _busy ? 'Holding room…' : 'Hold room · continue to pay', onPressed: _busy ? null : _hold),
          const SizedBox(height: 12),
          const Text(
            'Ten-minute hold. No charge until you confirm on the next screen.',
            style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }
}
