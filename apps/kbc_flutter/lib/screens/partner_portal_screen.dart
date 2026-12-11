import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../auth.dart';
import '../site_api.dart';
import '../theme.dart';
import '../widgets.dart';

class PartnerPortalScreen extends StatelessWidget {
  const PartnerPortalScreen({super.key});

  static const sections = [
    ('dashboard', 'Dashboard', 'earnings/summary'),
    ('quotes', 'Trip requests', 'quote-requests'),
    ('bookings', 'My trips', 'bookings'),
    ('vehicles', 'My cars', 'vehicles'),
    ('drivers', 'Drivers', 'vehicles'),
    ('earnings', 'Earnings', 'earnings/summary'),
    ('payouts', 'Payouts', 'payouts'),
    ('reviews', 'Reviews', 'reviews'),
    ('settings', 'Settings', 'bank'),
    ('support', 'Help', ''),
  ];

  @override
  Widget build(BuildContext context) {
    final signedIn = AuthScope.of(context).token != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Cab partner')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const PageTitle('Partner portal'),
          const PageSubtitle('Vehicles, bookings, quotes, earnings, and payouts.'),
          const SizedBox(height: 12),
          if (!signedIn) ...[
            PrimaryButton(label: 'Sign in', onPressed: () => context.push('/login')),
          ] else
            for (final section in sections)
              InfoCard(
                onTap: () => context.push('/cabs/partner/${section.$1}'),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(section.$2, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 16)),
                ),
              ),
        ],
      ),
    );
  }
}

class PartnerSectionScreen extends StatefulWidget {
  const PartnerSectionScreen({super.key, required this.section});

  final String section;

  @override
  State<PartnerSectionScreen> createState() => _PartnerSectionScreenState();
}

class _PartnerSectionScreenState extends State<PartnerSectionScreen> {
  bool _loading = true;
  String? _error;
  dynamic _data;
  final _reply = TextEditingController();
  final _name = TextEditingController();
  final _category = TextEditingController(text: 'sedan');
  final _seats = TextEditingController(text: '4');
  final _registration = TextEditingController();
  final _city = TextEditingController();
  final _account = TextEditingController();
  final _ifsc = TextEditingController();
  final _holder = TextEditingController();
  final _reviewId = TextEditingController();
  final _requestId = TextEditingController();
  final _cabType = TextEditingController();
  final _amount = TextEditingController();
  final _vehicleId = TextEditingController();
  final _netRate = TextEditingController();
  var _saving = false;

  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  @override
  void dispose() {
    _reply.dispose();
    _name.dispose();
    _category.dispose();
    _seats.dispose();
    _registration.dispose();
    _city.dispose();
    _account.dispose();
    _ifsc.dispose();
    _holder.dispose();
    _reviewId.dispose();
    _requestId.dispose();
    _cabType.dispose();
    _amount.dispose();
    _vehicleId.dispose();
    _netRate.dispose();
    super.dispose();
  }

  String get _path {
    for (final section in PartnerPortalScreen.sections) {
      if (section.$1 == widget.section) return section.$3;
    }
    return widget.section;
  }

  Future<void> _load() async {
    _started = true;
    if (widget.section == 'support') {
      setState(() => _loading = false);
      return;
    }
    final token = AuthScope.read(context).token;
    if (token == null || _path.isEmpty) {
      setState(() => _loading = false);
      return;
    }
    final result = await bookingGet('/v1/cab-partner/$_path', token: token);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = result.ok ? null : result.message;
      _data = result.data;
    });
  }

  Future<void> _send(String path, String method, Map<String, dynamic> payload, String okTitle) async {
    final token = AuthScope.read(context).token;
    if (token == null) return;
    setState(() => _saving = true);
    final result = await bookingSend('/v1/cab-partner/$path', method, payload, token: token);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!result.ok) {
      await showMessage(context, 'Could not save', result.message ?? 'Try again');
      return;
    }
    await showMessage(context, okTitle, 'Saved on your partner account.');
    _started = false;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final title = _sectionTitle(widget.section);
    final rows = asMaps(_data);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: _loading
          ? const LoadingBlock()
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                if (widget.section == 'support') ...[
                  const PageTitle('Help'),
                  const PageSubtitle('Same partner help desk as the website.'),
                  const SizedBox(height: 12),
                  LabeledField(label: 'Message', controller: _reply),
                  PrimaryButton(
                    label: 'Send',
                    onPressed: () => showMessage(context, 'Noted', 'Call the phone on your partner account if you need someone now.'),
                  ),
                ] else ...[
                  if (_error != null) Text(_error!, style: const TextStyle(color: AppColors.danger)),
                  if (rows.isEmpty && _data is Map) _MapBlock(data: asMap(_data)) else if (rows.isEmpty) const EmptyBlock(title: 'Nothing here yet'),
                  for (final row in rows)
                    InfoCard(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: _MapBlock(data: row),
                      ),
                    ),
                  if (widget.section == 'vehicles' || widget.section == 'drivers') ...[
                    const SizedBox(height: 8),
                    const PageTitle('Add a car'),
                    LabeledField(label: 'Name', controller: _name, textCapitalization: TextCapitalization.words),
                    LabeledField(label: 'Category', controller: _category),
                    LabeledField(label: 'Seats', controller: _seats, keyboardType: TextInputType.number),
                    LabeledField(label: 'Registration', controller: _registration, textCapitalization: TextCapitalization.characters),
                    LabeledField(label: 'Base city', controller: _city, textCapitalization: TextCapitalization.words),
                    PrimaryButton(
                      label: _saving ? 'Saving…' : 'Save car',
                      onPressed: _saving
                          ? null
                          : () {
                              final payload = <String, dynamic>{
                                'name': _name.text.trim(),
                                'category': _category.text.trim(),
                                'seats': int.tryParse(_seats.text.trim()) ?? 4,
                                'luggage_capacity': 2,
                                'ac': true,
                                'registration_number': _registration.text.trim(),
                                'base_city': _city.text.trim(),
                              };
                              if (widget.section == 'drivers' && _name.text.trim().isNotEmpty) {
                                payload['driver_name'] = _name.text.trim();
                              }
                              _send('vehicles', 'POST', payload, 'Car saved');
                            },
                    ),
                  ],
                  if (widget.section == 'settings') ...[
                    const SizedBox(height: 8),
                    const PageTitle('Bank details'),
                    LabeledField(label: 'Account holder', controller: _holder, textCapitalization: TextCapitalization.words),
                    LabeledField(label: 'Account number', controller: _account, keyboardType: TextInputType.number),
                    LabeledField(label: 'IFSC', controller: _ifsc, textCapitalization: TextCapitalization.characters),
                    PrimaryButton(
                      label: _saving ? 'Saving…' : 'Update bank',
                      onPressed: _saving
                          ? null
                          : () => _send('bank', 'PATCH', {
                              'bank_account_holder': _holder.text.trim(),
                              'bank_account_number': _account.text.trim(),
                              'bank_ifsc': _ifsc.text.trim(),
                            }, 'Bank updated'),
                    ),
                  ],
                  if (widget.section == 'quotes') ...[
                    const SizedBox(height: 8),
                    const PageTitle('Send a quote'),
                    LabeledField(label: 'Request id', controller: _requestId),
                    LabeledField(label: 'Cab type id', controller: _cabType),
                    LabeledField(label: 'Total amount', controller: _amount, keyboardType: TextInputType.number),
                    LabeledField(label: 'Message', controller: _reply),
                    PrimaryButton(
                      label: _saving ? 'Sending…' : 'Send quote',
                      onPressed: _saving
                          ? null
                          : () {
                              _send('quote-requests/${_requestId.text.trim()}/quotes', 'POST', {
                                'total_amount': num.tryParse(_amount.text.trim()) ?? 0,
                                'cab_type_id': _cabType.text.trim(),
                                'partner_message': _reply.text.trim(),
                                'valid_until': DateTime.now().toUtc().add(const Duration(hours: 6)).toIso8601String(),
                              }, 'Quote sent');
                            },
                    ),
                  ],
                  if (widget.section == 'vehicles') ...[
                    const SizedBox(height: 8),
                    const PageTitle('Set a net rate'),
                    LabeledField(label: 'Vehicle id', controller: _vehicleId),
                    LabeledField(label: 'One-way local net', controller: _netRate, keyboardType: TextInputType.number),
                    PrimaryButton(
                      label: _saving ? 'Saving…' : 'Save pricing',
                      onPressed: _saving
                          ? null
                          : () {
                              final net = num.tryParse(_netRate.text.trim()) ?? 0;
                              _send('vehicles/${_vehicleId.text.trim()}/pricing', 'PUT', {
                                'oneway_local_net': net,
                                'oneway_out_net': net,
                                'roundtrip_local_net': net,
                                'roundtrip_out_net': net,
                                'fullday_local_net': net,
                                'fullday_out_net': net,
                                'fullday_included_km': 80,
                                'fullday_included_hrs': 8,
                                'extra_km_net': 0,
                                'extra_hr_net': 0,
                                'driver_allowance_per_night': 0,
                                'night_charge': 0,
                              }, 'Pricing saved');
                            },
                    ),
                  ],
                  if (widget.section == 'reviews') ...[
                    const SizedBox(height: 8),
                    const PageTitle('Reply to a review'),
                    LabeledField(label: 'Review id', controller: _reviewId),
                    LabeledField(label: 'Reply', controller: _reply),
                    PrimaryButton(
                      label: _saving ? 'Saving…' : 'Send reply',
                      onPressed: _saving
                          ? null
                          : () => _send('reviews/${_reviewId.text.trim()}/reply', 'PATCH', {'partner_reply': _reply.text.trim()}, 'Reply sent'),
                    ),
                  ],
                ],
              ],
            ),
    );
  }
}

String _sectionTitle(String section) {
  for (final item in PartnerPortalScreen.sections) {
    if (item.$1 == section) return item.$2;
  }
  return section;
}

class _MapBlock extends StatelessWidget {
  const _MapBlock({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final lines = <String>[];
    for (final entry in data.entries) {
      final value = entry.value;
      if (value == null || value is Map || value is List) continue;
      final text = value.toString().trim();
      if (text.isEmpty) continue;
      lines.add('${entry.key}: $text');
      if (lines.length == 6) break;
    }
    if (lines.isEmpty) return const Text('Saved', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700));
    return Text(lines.join('\n'), style: const TextStyle(color: AppColors.ink, height: 1.4, fontWeight: FontWeight.w600));
  }
}
