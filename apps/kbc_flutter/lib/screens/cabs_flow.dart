import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../auth.dart';
import '../site_api.dart';
import '../theme.dart';
import '../widgets.dart';
import '../widgets/site_footer.dart';

class CabsScreen extends StatefulWidget {
  const CabsScreen({super.key, this.airport = false});

  final bool airport;

  @override
  State<CabsScreen> createState() => _CabsScreenState();
}

class _CabsScreenState extends State<CabsScreen> {
  final _from = TextEditingController(text: 'Delhi');
  final _to = TextEditingController(text: 'Agra');
  final _state = TextEditingController(text: 'Uttar Pradesh');
  final _date = TextEditingController();
  final _return = TextEditingController();
  final _people = TextEditingController(text: '2');
  String _trip = 'one_way';

  static const _routes = [
    ('Jaipur', 'Delhi', 'Delhi'),
    ('Jaipur', 'Agra', 'Uttar Pradesh'),
    ('Mumbai', 'Pune', 'Maharashtra'),
    ('Delhi', 'Agra', 'Uttar Pradesh'),
    ('Delhi', 'Shimla', 'Himachal Pradesh'),
    ('Jaipur', 'Udaipur', 'Rajasthan'),
    ('Mumbai', 'Goa', 'Goa'),
    ('Bangalore', 'Mysore', 'Karnataka'),
  ];

  static const _trips = [
    ('one_way', 'One way'),
    ('round_trip', 'Round trip'),
    ('full_day', 'Full day'),
    ('airport_transfer', 'Airport'),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.airport) _trip = 'airport_transfer';
    final day = DateTime.now().add(const Duration(days: 2));
    _date.text = _iso(day);
    _return.text = _iso(day.add(const Duration(days: 2)));
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    _state.dispose();
    _date.dispose();
    _return.dispose();
    _people.dispose();
    super.dispose();
  }

  String _iso(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  void _search() {
    context.push(Uri(path: '/cabs/results', queryParameters: {
      'pickup': _from.text.trim(),
      'drop': _to.text.trim(),
      'state': _state.text.trim(),
      'trip': _trip,
      'date': _date.text.trim(),
      if (_trip == 'round_trip') 'return': _return.text.trim(),
      'passengers': _people.text.trim().isEmpty ? '1' : _people.text.trim(),
    }).toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cabs')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const PageTitle('KBC Cabs'),
          const PageSubtitle('Local rides, hourly rentals, and airport transfers.'),
          const SizedBox(height: 14),
          const Text('Popular routes', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700, fontSize: 12)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final route in _routes)
                ActionChip(
                  label: Text('${route.$1} → ${route.$2}'),
                  onPressed: () {
                    setState(() {
                      _from.text = route.$1;
                      _to.text = route.$2;
                      _state.text = route.$3;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              for (final trip in _trips)
                ChoiceChip(
                  label: Text(trip.$2),
                  selected: _trip == trip.$1,
                  onSelected: (_) => setState(() => _trip = trip.$1),
                ),
            ],
          ),
          const SizedBox(height: 14),
          LabeledField(label: 'Pickup city', controller: _from, textCapitalization: TextCapitalization.words),
          _PlaceHints(controller: _from, onPick: (place) => setState(() => _from.text = place)),
          LabeledField(label: 'Drop city', controller: _to, textCapitalization: TextCapitalization.words),
          _PlaceHints(controller: _to, onPick: (place) => setState(() {
            _to.text = place;
          })),
          LabeledField(label: 'Drop state', controller: _state, textCapitalization: TextCapitalization.words),
          LabeledField(label: 'Travel date', controller: _date),
          if (_trip == 'round_trip') LabeledField(label: 'Return date', controller: _return),
          LabeledField(label: 'Passengers', controller: _people, keyboardType: TextInputType.number),
          PrimaryButton(label: 'Search cabs', onPressed: _search),
          const SizedBox(height: 12),
          PrimaryButton(label: 'My quotes', variant: ButtonVariant.secondary, onPressed: () => context.push('/cabs/quotes')),
          const SizedBox(height: 10),
          PrimaryButton(label: 'List your cab', variant: ButtonVariant.ghost, onPressed: () => context.push('/cabs/list')),
          const SizedBox(height: 6),
          PrimaryButton(label: 'Partner portal', variant: ButtonVariant.ghost, onPressed: () => context.push('/cabs/partner')),
          const SiteFooter(),
        ],
      ),
    );
  }
}

class _PlaceHints extends StatelessWidget {
  const _PlaceHints({required this.controller, required this.onPick});

  final TextEditingController controller;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final query = controller.text.trim();
        if (query.length < 3) return const SizedBox(height: 4);
        return FutureBuilder<SiteResult>(
          future: bookingGet('/v1/cabs/locations/autocomplete?q=${Uri.encodeQueryComponent(query)}&limit=5'),
          builder: (context, snapshot) {
            final rows = asMaps(snapshot.data?.data);
            if (rows.isEmpty) return const SizedBox(height: 4);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final row in rows.take(5))
                    ActionChip(
                      label: Text((row['label'] ?? row['locality'] ?? query).toString()),
                      onPressed: () {
                        final label = (row['locality'] ?? row['label'] ?? query).toString();
                        final city = label.split(',').first.trim();
                        onPick(city.isEmpty ? label : city);
                      },
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class CabResultsScreen extends StatefulWidget {
  const CabResultsScreen({super.key, required this.query});

  final Map<String, String> query;

  @override
  State<CabResultsScreen> createState() => _CabResultsScreenState();
}

class _CabResultsScreenState extends State<CabResultsScreen> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _rows = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final q = widget.query;
    final uri = Uri.parse('${bookingApiBase()}/v1/cabs/search').replace(queryParameters: {
      'pickup_city': q['pickup'] ?? '',
      'drop_city': q['drop'] ?? '',
      'drop_state': q['state'] ?? '',
      'trip_type': q['trip'] == 'airport_transfer' ? 'one_way' : (q['trip'] ?? 'one_way'),
      'travel_date': q['date'] ?? '',
      'passengers': q['passengers'] ?? '1',
      if ((q['return'] ?? '').isNotEmpty) 'return_date': q['return']!,
    });
    final result = await bookingGet(uri.toString().replaceFirst(bookingApiBase(), ''));
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = result.ok ? null : result.message;
      _rows = result.ok ? asMaps(result.data) : const [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.query;
    return Scaffold(
      appBar: AppBar(title: Text('${q['pickup']} → ${q['drop']}')),
      body: _loading
          ? const LoadingBlock(label: 'Finding cabs…')
          : _error != null
          ? EmptyBlock(title: 'Could not search cabs', detail: _error)
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                PageSubtitle('${q['date']} · ${q['passengers']} guests'),
                const SizedBox(height: 12),
                if (_rows.isEmpty)
                  Column(
                    children: [
                      const EmptyBlock(title: 'No cabs listed for this route', detail: 'Ask partners for a quote instead.'),
                      PrimaryButton(
                        label: 'Request quotes',
                        onPressed: () => context.push(Uri(path: '/cabs/book', queryParameters: q).toString()),
                      ),
                    ],
                  ),
                for (final cab in _rows)
                  InfoCard(
                    onTap: () => context.push(Uri(path: '/cabs/book', queryParameters: {
                      ...q,
                      'slug': (cab['slug'] ?? '').toString(),
                      'cabTypeId': (cab['cab_type_id'] ?? '').toString(),
                      'name': (cab['name'] ?? 'Cab').toString(),
                      'fare': (cab['total_fare'] ?? cab['total_amount'] ?? '').toString(),
                      'seats': (cab['seating_capacity'] ?? '').toString(),
                    }).toString()),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text((cab['name'] ?? 'Cab').toString(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.ink)),
                          const SizedBox(height: 4),
                          Text(
                            '${cab['cab_category'] ?? ''} · ${cab['seating_capacity'] ?? '-'} seats · ${cab['is_ac'] == true ? 'AC' : 'Non-AC'}',
                            style: const TextStyle(color: AppColors.muted, fontSize: 12),
                          ),
                          const SizedBox(height: 8),
                          Text('₹${cab['total_fare'] ?? cab['total_amount'] ?? '—'}', style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w800, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class CabBookScreen extends StatefulWidget {
  const CabBookScreen({super.key, required this.query});

  final Map<String, String> query;

  @override
  State<CabBookScreen> createState() => _CabBookScreenState();
}

class _CabBookScreenState extends State<CabBookScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _note = TextEditingController();
  Map<String, dynamic> _fare = const {};
  var _busy = false;
  var _filled = false;

  @override
  void initState() {
    super.initState();
    _loadFare();
  }

  Future<void> _loadFare() async {
    final cabTypeId = widget.query['cabTypeId'] ?? '';
    if (cabTypeId.isEmpty) return;
    final q = widget.query;
    final result = await bookingSend('/v1/cabs/fare', 'POST', {
      'cab_type_id': cabTypeId,
      'pickup_city': q['pickup'] ?? '',
      'drop_city': q['drop'] ?? '',
      'drop_state': q['state'] ?? '',
      'trip_type': q['trip'] == 'airport_transfer' ? 'one_way' : (q['trip'] ?? 'one_way'),
      'travel_date': q['date'] ?? '',
    });
    if (!mounted || !result.ok) return;
    setState(() => _fare = asMap(result.data));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    final guest = AuthScope.read(context).guest;
    if (guest == null) return;
    _filled = true;
    _name.text = guest.name;
    _phone.text = guest.phone ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final auth = AuthScope.read(context);
    if (auth.token == null) {
      context.push('/login');
      return;
    }
    final q = widget.query;
    setState(() => _busy = true);
    final result = await bookingSend('/v1/cabs/trip-requests', 'POST', {
      'trip_type': q['trip'] == 'full_day' ? 'hourly_rental' : (q['trip'] == 'airport_transfer' ? 'airport_transfer' : (q['trip'] ?? 'one_way')),
      'pickup_address': q['pickup'] ?? '',
      'pickup_city': q['pickup'] ?? '',
      'drop_address': q['drop'] ?? '',
      'drop_city': q['drop'] ?? '',
      'drop_state': q['state'],
      'pickup_at': '${q['date']}T09:00:00',
      if ((q['return'] ?? '').isNotEmpty) 'return_at': '${q['return']}T18:00:00',
      'passengers': int.tryParse(q['passengers'] ?? '') ?? 1,
      'additional_requirements': [
        if ((q['name'] ?? '').isNotEmpty) 'Preferred cab: ${q['name']}',
        if (_note.text.trim().isNotEmpty) _note.text.trim(),
        'Traveller ${_name.text.trim()} ${_phone.text.trim()}',
      ].join('. '),
    }, token: auth.token);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!result.ok) {
      await showMessage(context, 'Could not request', result.message ?? 'Try again');
      return;
    }
    final data = asMap(result.data);
    await showMessage(context, 'Quote requested', (data['request_number'] ?? 'Partners will send quotes.').toString());
    if (mounted) context.go('/cabs/quotes');
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.query;
    return Scaffold(
      appBar: AppBar(title: const Text('Book cab')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          PageTitle(q['name']?.isNotEmpty == true ? q['name']! : 'Request quotes'),
          PageSubtitle('${q['pickup']} → ${q['drop']} · ${q['date']}'),
          if ((q['fare'] ?? '').isNotEmpty || _fare.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              '₹${_fare['total_amount'] ?? q['fare']}',
              style: const TextStyle(color: AppColors.blue, fontSize: 22, fontWeight: FontWeight.w800),
            ),
            if (_fare['billed_km'] != null)
              Text('${_fare['billed_km']} km · GST ₹${_fare['gst_amount'] ?? 0}', style: const TextStyle(color: AppColors.muted)),
          ],
          const SizedBox(height: 16),
          LabeledField(label: 'Name', controller: _name, textCapitalization: TextCapitalization.words),
          LabeledField(label: 'Phone', controller: _phone, keyboardType: TextInputType.phone),
          LabeledField(label: 'Notes', controller: _note),
          PrimaryButton(label: _busy ? 'Sending…' : 'Request partner quotes', onPressed: _busy ? null : _send),
        ],
      ),
    );
  }
}

class CabQuotesScreen extends StatefulWidget {
  const CabQuotesScreen({super.key});

  @override
  State<CabQuotesScreen> createState() => _CabQuotesScreenState();
}

class _CabQuotesScreenState extends State<CabQuotesScreen> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _rows = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  var _started = false;

  Future<void> _load() async {
    if (_started) return;
    _started = true;
    final token = AuthScope.read(context).token;
    if (token == null) {
      setState(() => _loading = false);
      return;
    }
    final result = await bookingGet('/v1/cabs/trip-requests', token: token);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = result.ok ? null : result.message;
      _rows = result.ok ? asMaps(result.data) : const [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = AuthScope.of(context).token != null;
    return Scaffold(
      appBar: AppBar(title: const Text('My quotes')),
      body: !signedIn
          ? ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const PageTitle('My quotes'),
                const PageSubtitle('Sign in to see cab quote requests.'),
                const SizedBox(height: 16),
                PrimaryButton(label: 'Sign in', onPressed: () => context.push('/login')),
              ],
            )
          : _loading
          ? const LoadingBlock(label: 'Loading quotes…')
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                if (_error != null) Text(_error!, style: const TextStyle(color: AppColors.danger)),
                if (_rows.isEmpty) const EmptyBlock(title: 'No quote requests yet'),
                for (final row in _rows)
                  InfoCard(
                    onTap: () => context.push('/cabs/quotes/${row['id']}'),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text((row['request_number'] ?? 'Request').toString(), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                          const SizedBox(height: 4),
                          Text('${row['pickup_city'] ?? ''} → ${row['drop_city'] ?? ''}', style: const TextStyle(color: AppColors.muted)),
                          Text((row['status'] ?? '').toString(), style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class CabQuoteDetailScreen extends StatefulWidget {
  const CabQuoteDetailScreen({super.key, required this.id});

  final String id;

  @override
  State<CabQuoteDetailScreen> createState() => _CabQuoteDetailScreenState();
}

class _CabQuoteDetailScreenState extends State<CabQuoteDetailScreen> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _row = const {};

  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  Future<void> _load() async {
    final token = AuthScope.read(context).token;
    if (token == null) {
      setState(() => _loading = false);
      return;
    }
    final result = await bookingGet('/v1/cabs/trip-requests/${widget.id}', token: token);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = result.ok ? null : result.message;
      _row = asMap(result.data);
    });
  }

  Future<void> _accept(String quoteId) async {
    final token = AuthScope.read(context).token;
    if (token == null) return;
    final result = await bookingSend('/v1/cabs/trip-requests/${widget.id}/quotes/$quoteId/accept', 'POST', {}, token: token);
    if (!mounted) return;
    if (!result.ok) {
      await showMessage(context, 'Could not accept', result.message ?? 'Try again');
      return;
    }
    await _load();
  }

  Future<void> _cancel() async {
    final token = AuthScope.read(context).token;
    if (token == null) return;
    final result = await bookingSend('/v1/cabs/trip-requests/${widget.id}/cancel', 'POST', {}, token: token);
    if (!mounted) return;
    if (!result.ok) {
      await showMessage(context, 'Could not cancel', result.message ?? 'Try again');
      return;
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final quotes = asMaps(_row['quotes']);
    return Scaffold(
      appBar: AppBar(title: Text((_row['request_number'] ?? 'Quote').toString())),
      body: _loading
          ? const LoadingBlock()
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                if (_error != null) Text(_error!, style: const TextStyle(color: AppColors.danger)),
                PageTitle('${_row['pickup_city'] ?? ''} → ${_row['drop_city'] ?? ''}'),
                PageSubtitle((_row['status'] ?? '').toString()),
                const SizedBox(height: 12),
                if (quotes.isEmpty) const EmptyBlock(title: 'Waiting for partner quotes'),
                for (final quote in quotes)
                  InfoCard(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text((quote['partner_name'] ?? quote['business_name'] ?? 'Partner').toString(), style: const TextStyle(fontWeight: FontWeight.w800)),
                          Text('₹${quote['total_amount'] ?? '—'} · ${quote['status'] ?? ''}', style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w700)),
                          if (quote['partner_message'] != null) Text(quote['partner_message'].toString(), style: const TextStyle(color: AppColors.muted)),
                          const SizedBox(height: 8),
                          if (quote['status'] == 'sent' || quote['status'] == 'viewed')
                            PrimaryButton(label: 'Accept quote', onPressed: () => _accept(quote['id'].toString())),
                          if (quote['status'] == 'sent' || quote['status'] == 'viewed' || quote['status'] == 'accepted') ...[
                            const SizedBox(height: 8),
                            PrimaryButton(
                              label: 'Pay and confirm',
                              variant: ButtonVariant.secondary,
                              onPressed: () => context.push('/cabs/quotes/${widget.id}/book?quote=${quote['id']}'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                PrimaryButton(label: 'Cancel request', variant: ButtonVariant.danger, onPressed: _cancel),
              ],
            ),
    );
  }
}

class ListCabScreen extends StatefulWidget {
  const ListCabScreen({super.key});

  @override
  State<ListCabScreen> createState() => _ListCabScreenState();
}

class _ListCabScreenState extends State<ListCabScreen> {
  final _owner = TextEditingController();
  final _business = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  String _type = 'individual';
  var _busy = false;

  @override
  void dispose() {
    _owner.dispose();
    _business.dispose();
    _phone.dispose();
    _city.dispose();
    _state.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final token = AuthScope.read(context).token;
    if (token == null) {
      context.push('/login');
      return;
    }
    setState(() => _busy = true);
    final result = await bookingSend('/v1/cab-partner/applications', 'POST', {
      'registration_type': _type,
      'owner_name': _owner.text.trim(),
      if (_business.text.trim().isNotEmpty) 'business_name': _business.text.trim(),
      'primary_phone': _phone.text.trim(),
      'city': _city.text.trim(),
      'state': _state.text.trim(),
    }, token: token);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!result.ok) {
      await showMessage(context, 'Could not apply', result.message ?? 'Try again');
      return;
    }
    await showMessage(context, 'Application saved', 'Continue in the partner portal.');
    if (mounted) context.push('/cabs/partner');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('List your cab')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const PageTitle('Join KBC Cabs'),
          const PageSubtitle('Same partner application as the website.'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(label: const Text('Individual'), selected: _type == 'individual', onSelected: (_) => setState(() => _type = 'individual')),
              ChoiceChip(label: const Text('Agency'), selected: _type == 'agency', onSelected: (_) => setState(() => _type = 'agency')),
            ],
          ),
          const SizedBox(height: 12),
          LabeledField(label: 'Owner name', controller: _owner, textCapitalization: TextCapitalization.words),
          LabeledField(label: 'Business name', controller: _business, textCapitalization: TextCapitalization.words),
          LabeledField(label: 'Phone', controller: _phone, keyboardType: TextInputType.phone),
          LabeledField(label: 'City', controller: _city, textCapitalization: TextCapitalization.words),
          LabeledField(label: 'State', controller: _state, textCapitalization: TextCapitalization.words),
          PrimaryButton(label: _busy ? 'Saving…' : 'Submit application', onPressed: _busy ? null : _submit),
        ],
      ),
    );
  }
}

class CabQuoteBookScreen extends StatefulWidget {
  const CabQuoteBookScreen({super.key, required this.requestId, required this.quoteId});

  final String requestId;
  final String quoteId;

  @override
  State<CabQuoteBookScreen> createState() => _CabQuoteBookScreenState();
}

class _CabQuoteBookScreenState extends State<CabQuoteBookScreen> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _people = TextEditingController(text: '2');
  final _notes = TextEditingController();
  final _promo = TextEditingController();
  String _option = 'full_online';
  var _busy = false;
  var _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    final guest = AuthScope.read(context).guest;
    if (guest == null) return;
    _filled = true;
    final parts = guest.name.trim().split(RegExp(r'\s+'));
    _first.text = parts.isEmpty ? '' : parts.first;
    _last.text = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    _email.text = guest.email;
    _phone.text = guest.phone ?? '';
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _email.dispose();
    _phone.dispose();
    _people.dispose();
    _notes.dispose();
    _promo.dispose();
    super.dispose();
  }

  bool get _promoValid {
    final code = _promo.text.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');
    return code == 'KBCCABS10' || code == 'UNOCABS10';
  }

  Future<void> _pay() async {
    final token = AuthScope.read(context).token;
    if (token == null) {
      context.push('/login');
      return;
    }
    if (_promoValid) {
      final eligibility = await bookingGet('/v1/cabs/offers/eligibility', token: token);
      if (!mounted) return;
      final data = asMap(eligibility.data);
      if (eligibility.ok && data['already_used'] == true) {
        await showMessage(context, 'Promo used', (data['message'] ?? 'This account already used the first-ride offer.').toString());
        return;
      }
    }
    setState(() => _busy = true);
    final created = await bookingSend(
      '/v1/cabs/trip-requests/${widget.requestId}/quotes/${widget.quoteId}/book',
      'POST',
      {
        'guest_first_name': _first.text.trim(),
        'guest_last_name': _last.text.trim().isEmpty ? '.' : _last.text.trim(),
        'guest_email': _email.text.trim(),
        'guest_phone': _phone.text.replaceAll(RegExp(r'\D'), ''),
        'guest_country_code': '+91',
        'passengers': int.tryParse(_people.text.trim()) ?? 1,
        'special_instructions': _notes.text.trim(),
        'payment_option': _option,
        if (_promoValid) 'promo_code': 'KBCCABS10',
      },
      token: token,
    );
    if (!mounted) return;
    if (!created.ok) {
      setState(() => _busy = false);
      await showMessage(context, 'Could not book', created.message ?? 'Try again');
      return;
    }
    final data = asMap(created.data);
    final bookingId = (data['booking_id'] ?? data['id'] ?? '').toString();
    final conf = (data['confirmation_number'] ?? '').toString();
    final direct = data['is_direct_payment'] == true;
    final orderId = (data['razorpay_order_id'] ?? '').toString();
    final mock = data['is_mock_order'] == true || orderId.startsWith('order_mock_');
    if (!direct && mock && bookingId.isNotEmpty) {
      final verified = await bookingSend('/v1/cabs/bookings/$bookingId/verify', 'POST', {
        'razorpay_order_id': orderId,
        'razorpay_payment_id': 'pay_mock_${DateTime.now().millisecondsSinceEpoch}',
        'razorpay_signature': 'mock_signature',
      }, token: token);
      if (!mounted) return;
      setState(() => _busy = false);
      if (!verified.ok) {
        await showMessage(context, 'Payment failed', verified.message ?? 'Try again');
        return;
      }
    } else {
      setState(() => _busy = false);
      if (!direct && !mock) {
        await showMessage(context, 'Payment gateway', 'This quote uses live Razorpay. Enable mock payments on the booking server, or finish checkout on the website.');
        return;
      }
    }
    if (!mounted) return;
    context.go(Uri(path: '/cabs/confirmation', queryParameters: {'conf': conf}).toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cab payment')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const PageTitle('Confirm this quote'),
          const PageSubtitle('Same guest and payment step as the website cab checkout.'),
          const SizedBox(height: 12),
          LabeledField(label: 'First name', controller: _first, textCapitalization: TextCapitalization.words),
          LabeledField(label: 'Last name', controller: _last, textCapitalization: TextCapitalization.words),
          LabeledField(label: 'Email', controller: _email, keyboardType: TextInputType.emailAddress),
          LabeledField(label: 'Phone', controller: _phone, keyboardType: TextInputType.phone),
          LabeledField(label: 'Passengers', controller: _people, keyboardType: TextInputType.number),
          LabeledField(label: 'Notes', controller: _notes),
          const Text('How you pay', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(label: const Text('Pay online'), selected: _option == 'full_online', onSelected: (_) => setState(() => _option = 'full_online')),
              ChoiceChip(label: const Text('Commission now'), selected: _option == 'commission_and_driver', onSelected: (_) => setState(() => _option = 'commission_and_driver')),
              ChoiceChip(label: const Text('Pay the cab'), selected: _option == 'direct_to_cab_owner', onSelected: (_) => setState(() => _option = 'direct_to_cab_owner')),
            ],
          ),
          const SizedBox(height: 12),
          LabeledField(label: 'Promo code', controller: _promo, textCapitalization: TextCapitalization.characters),
          const Text('First cab ride: KBCCABS10 takes 10% off when the account is still eligible.', style: TextStyle(color: AppColors.muted, fontSize: 12)),
          const SizedBox(height: 12),
          PrimaryButton(label: _busy ? 'Paying…' : 'Pay and confirm', onPressed: _busy ? null : _pay),
        ],
      ),
    );
  }
}

class CabConfirmationScreen extends StatelessWidget {
  const CabConfirmationScreen({super.key, required this.conf});

  final String conf;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cab booked')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          const PageTitle('Your cab is booked'),
          PageSubtitle(conf.isEmpty ? 'The partner has your trip.' : 'Confirmation $conf'),
          const SizedBox(height: 16),
          PrimaryButton(label: 'My quotes', onPressed: () => context.go('/cabs/quotes')),
          const SizedBox(height: 10),
          PrimaryButton(label: 'Home', variant: ButtonVariant.secondary, onPressed: () => context.go('/')),
        ],
      ),
    );
  }
}
