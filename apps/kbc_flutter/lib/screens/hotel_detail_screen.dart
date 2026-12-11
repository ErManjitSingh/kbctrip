import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../stay.dart';
import '../theme.dart';
import '../widgets.dart';

String _label(Map<String, dynamic> row) {
  final name = row['name'] ?? row['title'] ?? row['label'];
  final price = row['priceMinor'] ?? row['price_minor'] ?? row['amount'];
  if (price == null) return (name ?? 'Item').toString();
  return '${name ?? 'Item'} · ₹$price';
}

class HotelDetailScreen extends StatefulWidget {
  const HotelDetailScreen({super.key, required this.slug, required this.stay});

  final String slug;
  final StayQuery stay;

  @override
  State<HotelDetailScreen> createState() => _HotelDetailScreenState();
}

class _HotelDetailScreenState extends State<HotelDetailScreen> {
  bool _loading = true;
  PropertyDetail? _property;
  List<AvailableRoom> _rooms = const [];
  List<Map<String, dynamic>> _places = const [];
  List<Map<String, dynamic>> _addons = const [];
  List<Map<String, dynamic>> _experiences = const [];
  String _currency = 'INR';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final stay = widget.stay;
    final results = await Future.wait([
      getPropertyDetail(widget.slug),
      getAvailability(widget.slug, stay.checkIn, stay.checkOut, adults: stay.adults, children: stay.children),
      getPublicRecords('/public/${widget.slug}/places'),
      getPublicRecords('/public/${widget.slug}/paid-services'),
      getPublicRecords('/public/${widget.slug}/experiences'),
    ]);
    if (!mounted) return;
    final detail = results[0] as PropertyDetail?;
    final availability = results[1] as Availability?;
    setState(() {
      _loading = false;
      _property = detail;
      _rooms = availability?.rooms ?? const [];
      _places = results[2] as List<Map<String, dynamic>>;
      _addons = results[3] as List<Map<String, dynamic>>;
      _experiences = results[4] as List<Map<String, dynamic>>;
      _currency = availability?.currency ?? detail?.currency ?? 'INR';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stay')),
      body: _loading
          ? const LoadingBlock(label: 'Loading stay…')
          : _property == null
          ? const EmptyBlock(title: 'Stay not found', detail: 'This listing may be unavailable.')
          : ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                if (_property!.photos.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: StayPhoto(
                      url: mediaUrl(_property!.photos.first),
                      height: 220,
                      radius: 16,
                    ),
                  ),
                PageTitle(_property!.name),
                PageSubtitle(
                  [_property!.city, _property!.state, _property!.country].whereType<String>().where((part) => part.isNotEmpty).join(' · '),
                ),
                const SizedBox(height: 10),
                Text(
                  '${formatStayDay(widget.stay.checkIn)} → ${formatStayDay(widget.stay.checkOut)} · ${stayNights(widget.stay)} nights · ${guestLabel(widget.stay)}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 13, fontWeight: FontWeight.w600),
                ),
                if (_property!.description != null) ...[
                  const SizedBox(height: 14),
                  Text(_property!.description!, style: const TextStyle(color: AppColors.ink, fontSize: 14, height: 1.5)),
                ],
                if (_places.isNotEmpty || _addons.isNotEmpty || _experiences.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  const Text('Around this stay', style: TextStyle(color: AppColors.ink, fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  for (final place in _places) Text(_label(place), style: const TextStyle(color: AppColors.muted, height: 1.4)),
                  for (final addon in _addons) Text('Add-on · ${_label(addon)}', style: const TextStyle(color: AppColors.ink, height: 1.4)),
                  for (final item in _experiences) Text('Experience · ${_label(item)}', style: const TextStyle(color: AppColors.ink, height: 1.4)),
                ],
                const SizedBox(height: 28),
                const Text(
                  'Available rooms',
                  style: TextStyle(color: AppColors.ink, fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                if (_rooms.isEmpty)
                  const EmptyBlock(title: 'No rooms for these dates', detail: 'Try different dates.')
                else
                  for (final room in _rooms)
                    if (room.ratePlans.isNotEmpty)
                      InfoCard(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(room.name, style: const TextStyle(color: AppColors.ink, fontSize: 16, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text(
                                'Up to ${room.maxOccupancy} · ${room.ratePlans.first.name}${room.ratePlans.first.refundable ? ' · Refundable' : ''}',
                                style: const TextStyle(color: AppColors.muted, fontSize: 12),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                formatPrice(room.ratePlans.first.totalMinor, _currency),
                                style: const TextStyle(color: AppColors.ink, fontSize: 18, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 12),
                              PrimaryButton(
                                label: 'Continue',
                                onPressed: () {
                                  final plan = room.ratePlans.first;
                                  context.push(
                                    stayPath('/hotel/${widget.slug}/checkout', widget.stay, {
                                      'roomTypeId': room.roomTypeId,
                                      'ratePlanId': plan.ratePlanId,
                                      'totalMinor': '${plan.totalMinor}',
                                      'roomName': room.name,
                                    }),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
              ],
            ),
    );
  }
}
