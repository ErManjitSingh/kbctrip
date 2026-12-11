import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../theme.dart';
import '../widgets.dart';
import '../widgets/site_footer.dart';

class PackagesScreen extends StatefulWidget {
  const PackagesScreen({super.key, this.destination});

  final String? destination;

  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  late final TextEditingController _query = TextEditingController(text: widget.destination ?? '');
  bool _loading = true;
  bool _offline = false;
  List<HolidayPackage> _rows = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(PackagesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.destination != widget.destination) {
      _query.text = widget.destination ?? '';
      _load();
    }
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final result = await listHolidayPackages(destination: _query.text);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _offline = result.offline;
      _rows = result.data?.packages ?? const [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PageTitle('Packages'),
                PageSubtitle('Holiday trips, priced per person.'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: TextField(
              controller: _query,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _load(),
              decoration: InputDecoration(
                hintText: 'Destination',
                filled: true,
                fillColor: AppColors.paper,
                prefixIcon: const Icon(Icons.search, color: AppColors.muted),
                suffixIcon: IconButton(onPressed: _load, icon: const Icon(Icons.arrow_forward, color: AppColors.blue)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.line)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.line)),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const LoadingBlock(label: 'Loading packages…')
                : _offline
                ? const EmptyBlock(title: 'Booking API looks offline', detail: 'Start the booking server on port 4000, then open Packages again.')
                : ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                    children: [
                      if (_rows.isEmpty) const EmptyBlock(title: 'No packages found', detail: 'Try another destination.'),
                      for (final pack in _rows)
                        InfoCard(
                          onTap: () => context.push('/package/${pack.slug}'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              StayPhoto(url: mediaUrl(pack.photos.isEmpty ? null : pack.photos.first), height: 168),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (pack.badge != null)
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 6),
                                        child: Text(pack.badge!.toUpperCase(), style: const TextStyle(color: AppColors.blue, fontSize: 11, fontWeight: FontWeight.w800)),
                                      ),
                                    Text(pack.title, style: const TextStyle(color: AppColors.ink, fontSize: 16, fontWeight: FontWeight.w700)),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${pack.destination} · ${pack.days}D / ${pack.nights}N',
                                      style: const TextStyle(color: AppColors.muted, fontSize: 12),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${formatPrice(pack.pricePerPersonMinor, pack.currency)} / person',
                                      style: const TextStyle(color: AppColors.blue, fontSize: 15, fontWeight: FontWeight.w800),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SiteFooter(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
