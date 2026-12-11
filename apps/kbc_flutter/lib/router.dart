import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/account_screen.dart';
import 'screens/cabs_flow.dart';
import 'screens/checkout_screen.dart';
import 'screens/confirmation_screen.dart';
import 'screens/home_screen.dart';
import 'screens/info_screen.dart';
import 'screens/hotel_detail_screen.dart';
import 'screens/hotels_screen.dart';
import 'screens/login_screen.dart';
import 'screens/more_screens.dart';
import 'screens/package_checkout_screen.dart';
import 'screens/package_detail_screen.dart';
import 'screens/packages_screen.dart';
import 'screens/partner_portal_screen.dart';
import 'screens/pay_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/trains_flow.dart';
import 'screens/trips_screen.dart';
import 'stay.dart';

GoRouter buildRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/', builder: (context, state) => const HomeScreen())]),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/hotels',
                builder: (context, state) => HotelsScreen(
                  key: ValueKey(state.uri.query),
                  stay: parseStay(state.uri.queryParameters),
                  offers: state.uri.queryParameters['offers'] == 'true',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/packages',
                builder: (context, state) => PackagesScreen(
                  key: ValueKey(state.uri.query),
                  destination: state.uri.queryParameters['destination'] ?? state.uri.queryParameters['q'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(routes: [GoRoute(path: '/trips', builder: (context, state) => const TripsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/account', builder: (context, state) => const AccountScreen())]),
        ],
      ),
      GoRoute(
        path: '/hotel/:slug/checkout',
        pageBuilder: (context, state) {
          final query = state.uri.queryParameters;
          return smoothPage(
            state,
            CheckoutScreen(
              slug: state.pathParameters['slug']!,
              stay: parseStay(query),
              roomTypeId: query['roomTypeId'] ?? '',
              ratePlanId: query['ratePlanId'] ?? '',
              roomName: query['roomName'] ?? '',
              totalMinor: int.tryParse(query['totalMinor'] ?? ''),
            ),
          );
        },
      ),
      GoRoute(
        path: '/hotel/:slug',
        pageBuilder: (context, state) => smoothPage(
          state,
          HotelDetailScreen(
            key: ValueKey('${state.pathParameters['slug']}${state.uri.query}'),
            slug: state.pathParameters['slug']!,
            stay: parseStay(state.uri.queryParameters),
          ),
        ),
      ),
      GoRoute(
        path: '/package/:slug/checkout',
        pageBuilder: (context, state) => smoothPage(state, PackageCheckoutScreen(slug: state.pathParameters['slug']!)),
      ),
      GoRoute(
        path: '/package/:slug',
        pageBuilder: (context, state) => smoothPage(state, PackageDetailScreen(slug: state.pathParameters['slug']!)),
      ),
      GoRoute(path: '/trains/results', pageBuilder: (context, state) {
        final query = state.uri.queryParameters;
        return smoothPage(
          state,
          TrainResultsScreen(
            from: query['from'] ?? '',
            to: query['to'] ?? '',
            date: query['date'] ?? '',
            coach: query['class'] ?? 'ALL',
          ),
        );
      }),
      GoRoute(path: '/trains/pnr', pageBuilder: (context, state) => smoothPage(state, const PnrScreen())),
      GoRoute(path: '/trains/live', pageBuilder: (context, state) => smoothPage(state, const LiveBoardScreen())),
      GoRoute(
        path: '/trains/:number',
        pageBuilder: (context, state) => smoothPage(
          state,
          TrainDetailScreen(
            number: state.pathParameters['number']!,
            name: state.uri.queryParameters['name'] ?? 'Train',
            from: state.uri.queryParameters['from'] ?? '',
            to: state.uri.queryParameters['to'] ?? '',
            date: state.uri.queryParameters['date'] ?? '',
            coach: state.uri.queryParameters['class'] ?? 'ALL',
          ),
        ),
      ),
      GoRoute(path: '/trains', pageBuilder: (context, state) => smoothPage(state, const TrainsScreen())),
      GoRoute(
        path: '/cabs/results',
        pageBuilder: (context, state) => smoothPage(state, CabResultsScreen(query: state.uri.queryParameters)),
      ),
      GoRoute(
        path: '/cabs/book',
        pageBuilder: (context, state) => smoothPage(state, CabBookScreen(query: state.uri.queryParameters)),
      ),
      GoRoute(
        path: '/cabs/quotes/:id/book',
        pageBuilder: (context, state) => smoothPage(
          state,
          CabQuoteBookScreen(requestId: state.pathParameters['id']!, quoteId: state.uri.queryParameters['quote'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/cabs/quotes/:id',
        pageBuilder: (context, state) => smoothPage(state, CabQuoteDetailScreen(id: state.pathParameters['id']!)),
      ),
      GoRoute(path: '/cabs/quotes', pageBuilder: (context, state) => smoothPage(state, const CabQuotesScreen())),
      GoRoute(path: '/cabs/list', pageBuilder: (context, state) => smoothPage(state, const ListCabScreen())),
      GoRoute(
        path: '/cabs/partner/:section',
        pageBuilder: (context, state) => smoothPage(state, PartnerSectionScreen(section: state.pathParameters['section']!)),
      ),
      GoRoute(path: '/cabs/partner', pageBuilder: (context, state) => smoothPage(state, const PartnerPortalScreen())),
      GoRoute(
        path: '/cabs/confirmation',
        pageBuilder: (context, state) => smoothPage(state, CabConfirmationScreen(conf: state.uri.queryParameters['conf'] ?? '')),
      ),
      GoRoute(
        path: '/cabs',
        pageBuilder: (context, state) => smoothPage(state, CabsScreen(airport: state.uri.queryParameters['airport'] == 'true')),
      ),
      GoRoute(path: '/flights', pageBuilder: (context, state) => smoothPage(state, const CatalogProductScreen(product: 'flights'))),
      GoRoute(path: '/buses', pageBuilder: (context, state) => smoothPage(state, const CatalogProductScreen(product: 'buses'))),
      GoRoute(path: '/activities', pageBuilder: (context, state) => smoothPage(state, const CatalogProductScreen(product: 'activities'))),
      GoRoute(path: '/offers', pageBuilder: (context, state) => smoothPage(state, const OffersScreen())),
      GoRoute(path: '/about', pageBuilder: (context, state) => smoothPage(state, const InfoScreen(page: 'about'))),
      GoRoute(path: '/careers', pageBuilder: (context, state) => smoothPage(state, const InfoScreen(page: 'careers'))),
      GoRoute(path: '/contact', pageBuilder: (context, state) => smoothPage(state, const InfoScreen(page: 'contact'))),
      GoRoute(path: '/help', pageBuilder: (context, state) => smoothPage(state, const InfoScreen(page: 'help'))),
      GoRoute(path: '/cancellation', pageBuilder: (context, state) => smoothPage(state, const InfoScreen(page: 'cancellation'))),
      GoRoute(path: '/safety', pageBuilder: (context, state) => smoothPage(state, const InfoScreen(page: 'safety'))),
      GoRoute(path: '/terms', pageBuilder: (context, state) => smoothPage(state, const InfoScreen(page: 'terms'))),
      GoRoute(path: '/privacy', pageBuilder: (context, state) => smoothPage(state, const InfoScreen(page: 'privacy'))),
      GoRoute(path: '/cookies', pageBuilder: (context, state) => smoothPage(state, const InfoScreen(page: 'cookies'))),
      GoRoute(
        path: '/explore/:product',
        pageBuilder: (context, state) => smoothPage(state, CatalogProductScreen(product: state.pathParameters['product'] ?? '')),
      ),
      GoRoute(
        path: '/pay',
        pageBuilder: (context, state) {
          final query = state.uri.queryParameters;
          return smoothPage(
            state,
            PayScreen(
              slug: query['slug'] ?? '',
              bookingId: query['bookingId'] ?? '',
              reference: query['reference'],
              totalMinor: int.tryParse(query['totalMinor'] ?? ''),
              holdExpiresAt: query['holdExpiresAt'],
            ),
          );
        },
      ),
      GoRoute(
        path: '/confirmation',
        pageBuilder: (context, state) => smoothPage(
          state,
          ConfirmationScreen(
            slug: state.uri.queryParameters['slug'] ?? '',
            bookingId: state.uri.queryParameters['bookingId'] ?? '',
          ),
        ),
      ),
      GoRoute(path: '/login', pageBuilder: (context, state) => smoothPage(state, const LoginScreen())),
      GoRoute(path: '/signup', pageBuilder: (context, state) => smoothPage(state, const SignupScreen())),
    ],
  );
}

CustomTransitionPage<void> smoothPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        height: 68,
        onDestinationSelected: (index) {
          navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.bed_outlined), selectedIcon: Icon(Icons.bed), label: 'Hotels'),
          NavigationDestination(icon: Icon(Icons.card_giftcard_outlined), selectedIcon: Icon(Icons.card_giftcard), label: 'Packages'),
          NavigationDestination(icon: Icon(Icons.confirmation_number_outlined), selectedIcon: Icon(Icons.confirmation_number), label: 'Trips'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }
}
