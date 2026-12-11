import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../stay.dart';
import '../theme.dart';
import '../widgets.dart';
import '../widgets/site_footer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _Deal {
  const _Deal({required this.kicker, required this.title, required this.detail, required this.image, required this.href});

  final String kicker;
  final String title;
  final String detail;
  final String image;
  final String href;
}

class _HomeScreenState extends State<HomeScreen> {
  static const _deals = [
    _Deal(
      kicker: 'Goa hotel sale',
      title: 'Up to 35% off',
      detail: 'On selected Goa stays',
      image: 'assets/home/offer-goa.jpg',
      href: '/hotels?city=Goa',
    ),
    _Deal(
      kicker: 'Holiday packages',
      title: '25% off',
      detail: 'Packages you can book now',
      image: 'assets/home/offer-flights.jpg',
      href: '/packages',
    ),
    _Deal(
      kicker: 'Weekend stays',
      title: 'Up to 20% off',
      detail: 'Selected hotels this weekend',
      image: 'assets/home/offer-weekend.jpg',
      href: '/offers',
    ),
  ];

  static const _places = [
    (name: 'Himachal', image: 'assets/home/dest-manali.jpg', href: '/packages?destination=Himachal'),
    (name: 'Kashmir', image: 'assets/home/dest-kashmir.jpg', href: '/packages?destination=Kashmir'),
    (name: 'Rajasthan', image: 'assets/home/dest-jaipur.jpg', href: '/packages?destination=Rajasthan'),
    (name: 'Goa', image: 'assets/home/dest-goa.jpg', href: '/packages?destination=Goa'),
  ];

  static const _services = [
    (label: 'Hotels', icon: Icons.bed_outlined, soft: false, href: '/hotels'),
    (label: 'Flights', icon: Icons.flight, soft: false, href: '/flights'),
    (label: 'Cabs', icon: Icons.directions_car_outlined, soft: false, href: '/cabs'),
    (label: 'Airport', icon: Icons.flight_land, soft: false, href: '/cabs?airport=true'),
    (label: 'Activities', icon: Icons.explore_outlined, soft: true, href: '/activities'),
    (label: 'Trains', icon: Icons.train_outlined, soft: true, href: '/trains'),
    (label: 'Packages', icon: Icons.card_giftcard_outlined, soft: true, href: '/packages'),
    (label: 'Offers', icon: Icons.local_offer_outlined, soft: true, href: '/offers'),
  ];

  final _dealsController = PageController();
  Timer? _dealTimer;
  var _dealPage = 0;
  var _dealHeld = false;
  List<HolidayPackage>? _packages;
  List<MarketplaceProperty>? _stays;
  var _packagesOffline = false;
  var _staysOffline = false;

  @override
  void initState() {
    super.initState();
    _dealTimer = Timer.periodic(const Duration(seconds: 5), (_) => _advanceDeal());
    _loadCatalog();
  }

  @override
  void dispose() {
    _dealTimer?.cancel();
    _dealsController.dispose();
    super.dispose();
  }

  void _advanceDeal() {
    if (!mounted || _dealHeld || !_dealsController.hasClients) return;
    final next = (_dealPage + 1) % _deals.length;
    _dealsController.animateToPage(next, duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
  }

  Future<void> _loadCatalog() async {
    final results = await Future.wait([listHolidayPackages(limit: 8), listProperties(page: 1)]);
    if (!mounted) return;
    final packages = results[0] as ApiResult<HolidayCatalog>;
    final stays = results[1] as ApiResult<MarketplaceCatalog>;
    setState(() {
      _packagesOffline = packages.offline;
      _staysOffline = stays.offline;
      _packages = packages.data?.packages ?? const [];
      _stays = stays.data?.properties ?? const [];
    });
  }

  void _openHotels({String? city}) {
    final stay = defaultStay();
    context.go(
      stayPath('/hotels', StayQuery(city: city, checkIn: stay.checkIn, checkOut: stay.checkOut, adults: stay.adults, children: stay.children)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.white,
      child: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            const _BrandStrip(),
            const SizedBox(height: 22),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 18,
              crossAxisSpacing: 8,
              childAspectRatio: 0.72,
              children: [
                for (final service in _services)
                  _ServiceTile(
                    label: service.label,
                    icon: service.icon,
                    soft: service.soft,
                    onTap: () {
                      if (service.href == '/hotels') {
                        _openHotels();
                      } else if (service.href == '/packages') {
                        context.go(service.href);
                      } else {
                        context.push(service.href);
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 22),
            const Text(
              'Limited-time deals',
              style: TextStyle(color: AppColors.ink, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 172,
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is ScrollStartNotification && notification.dragDetails != null) {
                    _dealHeld = true;
                  } else if (notification is ScrollEndNotification) {
                    _dealHeld = false;
                  }
                  return false;
                },
                child: PageView.builder(
                  controller: _dealsController,
                  itemCount: _deals.length,
                  onPageChanged: (index) => setState(() => _dealPage = index),
                  itemBuilder: (context, index) {
                    final deal = _deals[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: _DealCard(deal: deal, onTap: () => context.go(deal.href)),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _deals.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: i == _dealPage ? 14 : 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    decoration: BoxDecoration(
                      color: i == _dealPage ? AppColors.blue : const Color(0xFFD5DEEA),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.headset_mic_outlined, size: 15, color: AppColors.blue),
                SizedBox(width: 6),
                Text('24/7 support', style: TextStyle(color: Color(0xFF334155), fontSize: 12, fontWeight: FontWeight.w600)),
                SizedBox(width: 18),
                Icon(Icons.verified_outlined, size: 15, color: AppColors.blue),
                SizedBox(width: 6),
                Text('Verified stays', style: TextStyle(color: Color(0xFF334155), fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 22),
            const Text(
              'Also on KBC Trip',
              style: TextStyle(color: AppColors.ink, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final link in const [
                  ('Buses', '/buses'),
                  ('PNR status', '/trains/pnr'),
                  ('Live trains', '/trains/live'),
                  ('List your cab', '/cabs/list'),
                  ('Cab partner', '/cabs/partner'),
                  ('My quotes', '/cabs/quotes'),
                ])
                  ActionChip(label: Text(link.$1), onPressed: () => context.push(link.$2)),
              ],
            ),
            const SizedBox(height: 22),
            const Text(
              'Get inspired for your next trip',
              style: TextStyle(color: AppColors.ink, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 168,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: _places.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final place = _places[index];
                  final width = MediaQuery.sizeOf(context).width * 0.72;
                  return SizedBox(
                    width: width,
                    child: _PhotoCard(image: place.image, label: place.name, onTap: () => context.go(place.href)),
                  );
                },
              ),
            ),
            const SizedBox(height: 26),
            _SectionHead(title: 'Curated trips, ready to book', action: 'View all', onAction: () => context.go('/packages')),
            const SizedBox(height: 12),
            _CatalogRail(
              loading: _packages == null && !_packagesOffline,
              offline: _packagesOffline,
              empty: 'Packages will appear when the booking server is running.',
              children: [
                for (final pack in _packages ?? const <HolidayPackage>[])
                  _MiniCard(
                    title: pack.title,
                    meta: '${pack.destination} · ${pack.days}D/${pack.nights}N',
                    price: formatPrice(pack.pricePerPersonMinor, pack.currency),
                    image: mediaUrl(pack.photos.isEmpty ? null : pack.photos.first),
                    onTap: () => context.push('/package/${pack.slug}'),
                  ),
              ],
            ),
            const SizedBox(height: 26),
            _SectionHead(title: 'Places guests actually book', action: 'View all', onAction: () => _openHotels()),
            const SizedBox(height: 12),
            _CatalogRail(
              loading: _stays == null && !_staysOffline,
              offline: _staysOffline,
              empty: 'Stays will appear when the booking server is running.',
              children: [
                for (final stay in _stays ?? const <MarketplaceProperty>[])
                  _MiniCard(
                    title: stay.name,
                    meta: [stay.city, stay.state].whereType<String>().where((part) => part.isNotEmpty).join(', '),
                    price: formatPrice(stay.startingPriceMinor, stay.currency),
                    image: mediaUrl(stay.photos.isEmpty ? null : stay.photos.first),
                    onTap: () => context.push(stayPath('/hotel/${stay.slug}', defaultStay())),
                  ),
              ],
            ),
            const SiteFooter(),
          ],
        ),
      ),
    );
  }
}

class _BrandStrip extends StatelessWidget {
  const _BrandStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: AppColors.paper, borderRadius: BorderRadius.circular(12)),
      child: const Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: Color(0xFF0C1210), borderRadius: BorderRadius.all(Radius.circular(8))),
            child: SizedBox(
              width: 36,
              height: 36,
              child: Center(
                child: Text('K', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
              ),
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('KBC Trip', style: TextStyle(color: AppColors.ink, fontSize: 13, fontWeight: FontWeight.w700)),
                Text(
                  'Hotels, packages, cabs and trains',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.label, required this.icon, required this.soft, required this.onTap});

  final String label;
  final IconData icon;
  final bool soft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: soft ? const Color(0xFFE8F1FF) : AppColors.blue, shape: BoxShape.circle),
            child: SizedBox(
              width: 56,
              height: 56,
              child: Icon(icon, color: soft ? AppColors.blue : Colors.white, size: 26),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.ink, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _DealCard extends StatelessWidget {
  const _DealCard({required this.deal, required this.onTap});

  final _Deal deal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.blue,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              flex: 12,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(deal.kicker.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.4)),
                    const SizedBox(height: 4),
                    Text(deal.title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
                    const SizedBox(height: 4),
                    Text(deal.detail, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)),
                      child: const Text('Book now', style: TextStyle(color: AppColors.blue, fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 8,
              child: Image.asset(deal.image, height: 172, fit: BoxFit.cover, gaplessPlayback: true),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({required this.image, required this.label, required this.onTap});

  final String image;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(image, fit: BoxFit.cover, gaplessPlayback: true),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0x99000000)]),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700, shadows: [Shadow(blurRadius: 8, color: Color(0x73000000))])),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.title, required this.action, required this.onAction});

  final String title;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: const TextStyle(color: AppColors.ink, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(action, style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

class _CatalogRail extends StatelessWidget {
  const _CatalogRail({required this.loading, required this.offline, required this.empty, required this.children});

  final bool loading;
  final bool offline;
  final String empty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox(
        height: 196,
        child: _RailSkeleton(),
      );
    }
    if (offline || children.isEmpty) {
      return Text(empty, style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.4));
    }
    return SizedBox(
      height: 214,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: children.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) => children[index],
      ),
    );
  }
}

class _RailSkeleton extends StatelessWidget {
  const _RailSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      separatorBuilder: (context, index) => const SizedBox(width: 10),
      itemBuilder: (context, index) => Container(
        width: 180,
        decoration: BoxDecoration(color: AppColors.paper, borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({required this.title, required this.meta, required this.price, required this.image, required this.onTap});

  final String title;
  final String meta;
  final String price;
  final String? image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.line)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StayPhoto(url: image, height: 104),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.ink, fontSize: 13, fontWeight: FontWeight.w700, height: 1.25)),
                      const SizedBox(height: 4),
                      Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                      const SizedBox(height: 6),
                      Text(price, style: const TextStyle(color: AppColors.blue, fontSize: 13, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
