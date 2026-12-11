import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kbc_trip/api.dart';
import 'package:kbc_trip/main.dart';
import 'package:kbc_trip/stay.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('stay dates default to a two-night window', () {
    final stay = defaultStay();
    expect(stayNights(stay), 2);
    expect(stay.adults, 2);
    expect(parseStay({'checkIn': '2026-01-10', 'checkOut': '2026-01-10'}).checkOut, '2026-01-12');
  });

  test('prices are shown in rupees from minor units', () {
    expect(formatPrice(123456700), '₹12,34,567');
    expect(formatPrice(null), 'Price on request');
  });

  testWidgets('home explains the trip search', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KbcApp());
    await tester.pump();
    expect(find.text('KBC Trip'), findsOneWidget);
    expect(find.text('Hotels'), findsWidgets);
    expect(find.text('Packages'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });
}
