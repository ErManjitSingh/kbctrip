import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../auth.dart';
import '../theme.dart';
import '../widgets.dart';

class PackageCheckoutScreen extends StatefulWidget {
  const PackageCheckoutScreen({super.key, required this.slug});

  final String slug;

  @override
  State<PackageCheckoutScreen> createState() => _PackageCheckoutScreenState();
}

class _PackageCheckoutScreenState extends State<PackageCheckoutScreen> {
  HolidayPackage? _package;
  bool _loading = true;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _date = TextEditingController();
  final _adults = TextEditingController(text: '2');
  final _message = TextEditingController();
  var _busy = false;
  var _filled = false;

  @override
  void initState() {
    super.initState();
    final day = DateTime.now().add(const Duration(days: 14));
    _date.text = '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    final guest = AuthScope.read(context).guest;
    if (guest == null) return;
    _filled = true;
    _name.text = guest.name;
    _email.text = guest.email;
    _phone.text = guest.phone ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _date.dispose();
    _adults.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final pack = await getHolidayPackage(widget.slug);
    if (!mounted) return;
    setState(() {
      _package = pack;
      _loading = false;
    });
  }

  Future<void> _send() async {
    if (_name.text.trim().isEmpty || _email.text.trim().isEmpty || _phone.text.trim().isEmpty) {
      await showMessage(context, 'Missing details', 'Name, email, and phone are required.');
      return;
    }
    setState(() => _busy = true);
    try {
      final result = await enquireHolidayPackage(
        widget.slug,
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        message: 'Travel ${_date.text}, ${_adults.text} adults. ${_message.text.trim()}',
      );
      if (!mounted) return;
      await showMessage(context, 'Checkout request sent', result.reference.isEmpty ? 'We will confirm this trip.' : 'Reference ${result.reference}');
    } on ApiException catch (error) {
      if (!mounted) return;
      await showMessage(context, 'Could not send', error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pack = _package;
    return Scaffold(
      appBar: AppBar(title: const Text('Package checkout')),
      body: _loading
          ? const LoadingBlock(label: 'Loading checkout…')
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                PageTitle(pack?.title ?? 'Package'),
                PageSubtitle(pack == null ? 'This package could not be loaded.' : '${pack.destination} · ${pack.days}D/${pack.nights}N'),
                if (pack != null) ...[
                  const SizedBox(height: 8),
                  Text('${formatPrice(pack.pricePerPersonMinor, pack.currency)} / person', style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w800, fontSize: 20)),
                ],
                const SizedBox(height: 16),
                LabeledField(label: 'Travel date', controller: _date),
                LabeledField(label: 'Adults', controller: _adults, keyboardType: TextInputType.number),
                LabeledField(label: 'Name', controller: _name, textCapitalization: TextCapitalization.words),
                LabeledField(label: 'Email', controller: _email, keyboardType: TextInputType.emailAddress),
                LabeledField(label: 'Phone', controller: _phone, keyboardType: TextInputType.phone),
                LabeledField(label: 'Notes', controller: _message),
                PrimaryButton(label: _busy ? 'Sending…' : 'Confirm enquiry', onPressed: _busy ? null : _send),
              ],
            ),
    );
  }
}
