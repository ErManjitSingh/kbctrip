import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../site_api.dart';
import '../stations.dart';
import '../theme.dart';
import '../widgets.dart';
import '../widgets/site_footer.dart';

const _classes = ['ALL', 'SL', '3A', '2A', '1A', 'CC'];

class TrainsScreen extends StatefulWidget {
  const TrainsScreen({super.key});

  @override
  State<TrainsScreen> createState() => _TrainsScreenState();
}

class _TrainsScreenState extends State<TrainsScreen> {
  final _from = TextEditingController(text: 'NDLS');
  final _to = TextEditingController(text: 'BCT');
  final _date = TextEditingController();
  String _coach = 'ALL';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now().add(const Duration(days: 1));
    _date.text = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    _date.dispose();
    super.dispose();
  }

  void _search() {
    final from = _from.text.trim().toUpperCase();
    final to = _to.text.trim().toUpperCase();
    if (from.length < 2 || to.length < 2) {
      showMessage(context, 'Stations', 'Enter station codes such as NDLS and BCT.');
      return;
    }
    context.push(Uri(path: '/trains/results', queryParameters: {
      'from': from,
      'to': to,
      'date': _date.text.trim(),
      'class': _coach,
    }).toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trains')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [Color(0xFF0F294D), Color(0xFF1E4D8C)]),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('INDIAN RAILWAYS', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                SizedBox(height: 8),
                Text('Find trains. Check seats. Track live.', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, height: 1.15)),
                SizedBox(height: 8),
                Text('Search routes and PNR status. Ticket booking opens on IRCTC.', style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LabeledField(label: 'From station code', controller: _from, textCapitalization: TextCapitalization.characters),
          _StationHints(query: _from),
          LabeledField(label: 'To station code', controller: _to, textCapitalization: TextCapitalization.characters),
          _StationHints(query: _to),
          LabeledField(label: 'Date (YYYY-MM-DD)', controller: _date),
          const Text('Class', style: TextStyle(color: Color(0xFF3F3B44), fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final item in _classes)
                ChoiceChip(
                  label: Text(item),
                  selected: _coach == item,
                  onSelected: (_) => setState(() => _coach = item),
                ),
            ],
          ),
          const SizedBox(height: 16),
          PrimaryButton(label: 'Search trains', onPressed: _search),
          const SizedBox(height: 18),
          _LinkCard(title: 'PNR status', detail: 'Check a 10-digit PNR.', onTap: () => context.push('/trains/pnr')),
          _LinkCard(title: 'Live board', detail: 'Trains at a station, or track by number.', onTap: () => context.push('/trains/live')),
          const _LinkCard(title: 'Seat and fare', detail: 'Open a result to check class-wise availability before IRCTC.'),
          const SiteFooter(),
        ],
      ),
    );
  }
}

class _StationHints extends StatelessWidget {
  const _StationHints({required this.query});
  final TextEditingController query;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: query,
      builder: (context, _) {
        final matches = filterStations(query.text);
        if (query.text.trim().length < 2 || matches.isEmpty) return const SizedBox(height: 4);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final station in matches)
                ActionChip(
                  label: Text('${station.code} · ${station.city}'),
                  onPressed: () => query.text = station.code,
                ),
            ],
          ),
        );
      },
    );
  }
}

class TrainResultsScreen extends StatefulWidget {
  const TrainResultsScreen({super.key, required this.from, required this.to, required this.date, required this.coach});

  final String from;
  final String to;
  final String date;
  final String coach;

  @override
  State<TrainResultsScreen> createState() => _TrainResultsScreenState();
}

class _TrainResultsScreenState extends State<TrainResultsScreen> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _rows = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await webGet('/api/trains/search?from=${widget.from}&to=${widget.to}&date=${widget.date}');
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = result.ok ? null : result.message;
      _rows = result.ok ? asMaps(result.data) : const [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.from} → ${widget.to}')),
      body: _loading
          ? const LoadingBlock(label: 'Searching trains…')
          : _error != null
          ? EmptyBlock(title: 'Could not search', detail: _error)
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                PageSubtitle('${widget.date} · ${widget.coach} · ${_rows.length} trains'),
                const SizedBox(height: 12),
                if (_rows.isEmpty) const EmptyBlock(title: 'No trains found', detail: 'Try another date or station code.'),
                for (final row in _rows)
                  InfoCard(
                    onTap: () {
                      final number = trainNumberOf(row);
                      if (number.isEmpty) return;
                      context.push(Uri(path: '/trains/$number', queryParameters: {
                        'from': widget.from,
                        'to': widget.to,
                        'date': widget.date,
                        'class': widget.coach == 'ALL' ? 'SL' : widget.coach,
                        'name': trainNameOf(row),
                      }).toString());
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(trainNumberOf(row), style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w800, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(trainNameOf(row), style: const TextStyle(color: AppColors.ink, fontSize: 16, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text(
                            '${firstField(row, ['from_std', 'departureTime', 'departure', 'fromTime'])} → ${firstField(row, ['to_sta', 'arrivalTime', 'arrival', 'toTime'])}',
                            style: const TextStyle(color: AppColors.muted, fontSize: 13),
                          ),
                          Text('Duration ${firstField(row, ['duration', 'travelTime', 'time'])}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class TrainDetailScreen extends StatefulWidget {
  const TrainDetailScreen({
    super.key,
    required this.number,
    required this.name,
    required this.from,
    required this.to,
    required this.date,
    required this.coach,
  });

  final String number;
  final String name;
  final String from;
  final String to;
  final String date;
  final String coach;

  @override
  State<TrainDetailScreen> createState() => _TrainDetailScreenState();
}

class _TrainDetailScreenState extends State<TrainDetailScreen> {
  bool _loading = true;
  String? _error;
  dynamic _info;
  dynamic _seats;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final info = await webGet('/api/trains/train/${widget.number}?date=${widget.date}');
    final seats = await webGet('/api/trains/availability?train=${widget.number}&from=${widget.from}&to=${widget.to}&date=${widget.date}&class=${widget.coach}');
    if (!mounted) return;
    setState(() {
      _loading = false;
      _info = info.data;
      _seats = seats.data;
      _error = info.ok ? null : info.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.number)),
      body: _loading
          ? const LoadingBlock(label: 'Loading train…')
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                PageTitle(widget.name.isEmpty ? 'Train ${widget.number}' : widget.name),
                PageSubtitle('${widget.from} → ${widget.to} · ${widget.date} · ${widget.coach}'),
                if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: const TextStyle(color: AppColors.danger))],
                const SizedBox(height: 16),
                const Text('Availability and fare', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 16)),
                const SizedBox(height: 8),
                Text(_pretty(_seats ?? _info), style: const TextStyle(color: AppColors.ink, fontSize: 13, height: 1.4)),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: 'Book on IRCTC',
                  onPressed: () => launchUrl(Uri.parse('https://www.irctc.co.in/nget/train-search'), mode: LaunchMode.externalApplication),
                ),
              ],
            ),
    );
  }
}

class PnrScreen extends StatefulWidget {
  const PnrScreen({super.key});

  @override
  State<PnrScreen> createState() => _PnrScreenState();
}

class _PnrScreenState extends State<PnrScreen> {
  final _pnr = TextEditingController();
  bool _loading = false;
  String? _error;
  dynamic _data;

  @override
  void dispose() {
    _pnr.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final pnr = _pnr.text.replaceAll(RegExp(r'\D'), '');
    if (pnr.length != 10) {
      setState(() => _error = 'Enter a valid 10-digit PNR');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await webGet('/api/trains/pnr?pnr=$pnr');
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = result.ok ? null : result.message;
      _data = result.data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PNR status')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const PageTitle('PNR status'),
          const PageSubtitle('Check chart and passenger status for any 10-digit PNR.'),
          const SizedBox(height: 16),
          LabeledField(label: 'PNR', controller: _pnr, keyboardType: TextInputType.number),
          PrimaryButton(label: _loading ? 'Checking…' : 'Check PNR', onPressed: _loading ? null : _check),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!, style: const TextStyle(color: AppColors.danger))),
          if (_data != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(_pretty(_data), style: const TextStyle(height: 1.4))),
        ],
      ),
    );
  }
}

class LiveBoardScreen extends StatefulWidget {
  const LiveBoardScreen({super.key});

  @override
  State<LiveBoardScreen> createState() => _LiveBoardScreenState();
}

class _LiveBoardScreenState extends State<LiveBoardScreen> {
  final _code = TextEditingController(text: 'NDLS');
  final _number = TextEditingController();
  bool _loading = false;
  String? _error;
  dynamic _data;

  @override
  void dispose() {
    _code.dispose();
    _number.dispose();
    super.dispose();
  }

  Future<void> _station() async {
    setState(() => _loading = true);
    final result = await webGet('/api/trains/station/${_code.text.trim().toUpperCase()}/live?hours=2');
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = result.ok ? null : result.message;
      _data = result.data;
    });
  }

  Future<void> _train() async {
    final number = _number.text.replaceAll(RegExp(r'\D'), '');
    if (number.length != 5) {
      setState(() => _error = 'Enter a 5-digit train number');
      return;
    }
    final today = DateTime.now();
    final date = '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    setState(() => _loading = true);
    final result = await webGet('/api/trains/train/$number?date=$date');
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = result.ok ? null : result.message;
      _data = result.data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live board')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const PageTitle('Live board'),
          const PageSubtitle('See trains at a station or track a train by number.'),
          const SizedBox(height: 16),
          LabeledField(label: 'Station code', controller: _code, textCapitalization: TextCapitalization.characters),
          PrimaryButton(label: _loading ? 'Loading…' : 'Station live board', onPressed: _loading ? null : _station),
          const SizedBox(height: 16),
          LabeledField(label: 'Train number', controller: _number, keyboardType: TextInputType.number),
          PrimaryButton(label: 'Track train', variant: ButtonVariant.secondary, onPressed: _loading ? null : _train),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!, style: const TextStyle(color: AppColors.danger))),
          if (_data != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(_pretty(_data), style: const TextStyle(height: 1.35, fontSize: 13))),
        ],
      ),
    );
  }
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({required this.title, required this.detail, this.onTap});
  final String title;
  final String detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: AppColors.ink, fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(detail, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

String _pretty(dynamic value) {
  if (value == null) return 'No details yet.';
  if (value is Map || value is List) {
    final text = value.toString();
    return text.length > 1800 ? '${text.substring(0, 1800)}…' : text;
  }
  return value.toString();
}
