import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../stay.dart';
import '../theme.dart';
import '../widgets.dart';
import '../widgets/site_footer.dart';

class HotelsScreen extends StatefulWidget {
  const HotelsScreen({super.key, required this.stay, this.offers = false});

  final StayQuery stay;
  final bool offers;

  @override
  State<HotelsScreen> createState() => _HotelsScreenState();
}

class _HotelsScreenState extends State<HotelsScreen> {
  late final TextEditingController _city = TextEditingController(text: widget.stay.city ?? '');
  bool _loading = true;
  bool _offline = false;
  int _total = 0;
  List<MarketplaceProperty> _rows = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(HotelsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stay.city != widget.stay.city) {
      _city.text = widget.stay.city ?? '';
      _load();
    }
  }

  @override
  void dispose() {
    _city.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final city = _city.text.trim();
    final result = await listProperties(city: city.isEmpty ? null : city);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _offline = result.offline;
      _rows = result.data?.properties ?? const [];
      _total = result.data?.total ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final stay = widget.stay;
    final where = stay.city == null ? '' : '${stay.city} · ';
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageTitle('Hotels'),
                PageSubtitle('$where${stay.checkIn} → ${stay.checkOut} · $_total places'),
                if (widget.offers) ...[
                  const SizedBox(height: 10),
                  Text('Weekend stays · up to 20% off', style: TextStyle(color: AppColors.blue, fontWeight: FontWeight.w700)),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
            child: TextField(
              controller: _city,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _load(),
              decoration: InputDecoration(
                hintText: 'City, hotel or area',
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
                ? const LoadingBlock(label: 'Loading stays…')
                : _offline
                ? const EmptyBlock(
                    title: 'Booking API looks offline',
                    detail: 'Start the booking server on port 4000, then open Stays again.',
                  )
                : ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                    children: [
                      if (_rows.isEmpty) const EmptyBlock(title: 'No stays found', detail: 'Try another city.'),
                      for (final item in _rows)
                        InfoCard(
                          onTap: () => context.push(
                            stayPath('/hotel/${item.slug}', stay),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              StayPhoto(url: mediaUrl(item.photos.isEmpty ? null : item.photos.first)),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: const TextStyle(
                                        color: AppColors.ink,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      [item.city, item.state].whereType<String>().where((part) => part.isNotEmpty).join(' · ').ifEmpty(item.country),
                                      style: const TextStyle(color: AppColors.muted, fontSize: 12),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      formatPrice(item.startingPriceMinor, item.currency),
                                      style: const TextStyle(color: AppColors.ink, fontSize: 15, fontWeight: FontWeight.w800),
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

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
