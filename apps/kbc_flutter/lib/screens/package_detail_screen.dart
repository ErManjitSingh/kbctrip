import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../auth.dart';
import '../theme.dart';
import '../widgets.dart';

class PackageDetailScreen extends StatefulWidget {
  const PackageDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  State<PackageDetailScreen> createState() => _PackageDetailScreenState();
}

class _PackageDetailScreenState extends State<PackageDetailScreen> {
  bool _loading = true;
  HolidayPackage? _package;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  var _prefilled = false;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    final guest = AuthScope.of(context).guest;
    if (guest == null) return;
    _prefilled = true;
    _name.text = guest.name;
    _email.text = guest.email;
    _phone.text = guest.phone ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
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

  Future<void> _enquire() async {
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
        message: 'Enquiry from the KBC Trip app',
      );
      if (!mounted) return;
      await showMessage(context, 'Enquiry sent', result.reference.isEmpty ? 'We will contact you shortly.' : 'Reference ${result.reference}');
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
      appBar: AppBar(title: const Text('Package')),
      body: _loading
          ? const LoadingBlock(label: 'Loading package…')
          : pack == null
          ? const EmptyBlock(title: 'Package not found')
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                if (pack.photos.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: StayPhoto(url: mediaUrl(pack.photos.first), height: 220, radius: 16),
                  ),
                PageTitle(pack.title),
                PageSubtitle('${pack.destination} · ${pack.days} days / ${pack.nights} nights'),
                const SizedBox(height: 12),
                Text(
                  '${formatPrice(pack.pricePerPersonMinor, pack.currency)} / person',
                  style: const TextStyle(color: AppColors.blue, fontSize: 22, fontWeight: FontWeight.w800),
                ),
                if (pack.description != null) ...[
                  const SizedBox(height: 14),
                  Text(pack.description!, style: const TextStyle(color: AppColors.ink, fontSize: 14, height: 1.5)),
                ],
                if (pack.inclusions.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  const Text('Included', style: TextStyle(color: AppColors.ink, fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  for (final item in pack.inclusions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check, size: 16, color: AppColors.blue),
                          const SizedBox(width: 8),
                          Expanded(child: Text(item, style: const TextStyle(color: AppColors.ink, fontSize: 14))),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 24),
                const Text('Enquire', style: TextStyle(color: AppColors.ink, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text('Same request the website sends. No payment on this step.', style: TextStyle(color: AppColors.muted, fontSize: 13)),
                const SizedBox(height: 14),
                LabeledField(label: 'Name', controller: _name, textCapitalization: TextCapitalization.words),
                LabeledField(label: 'Email', controller: _email, keyboardType: TextInputType.emailAddress),
                LabeledField(label: 'Phone', controller: _phone, keyboardType: TextInputType.phone),
                PrimaryButton(label: _busy ? 'Sending…' : 'Send enquiry', onPressed: _busy ? null : _enquire),
                const SizedBox(height: 10),
                PrimaryButton(
                  label: 'Checkout',
                  variant: ButtonVariant.secondary,
                  onPressed: () => context.push('/package/${widget.slug}/checkout'),
                ),
              ],
            ),
    );
  }
}
