import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crocky/app.dart';
import 'package:crocky/core/routes/app_routes.dart';
import 'package:crocky/core/widgets/glass_nav_bar.dart';
import 'package:crocky/features/onboarding/presentation/onboarding_screen.dart';
import 'package:crocky/features/profile/data/mock_data.dart';
import 'package:crocky/features/profile/presentation/add_address_screen.dart';
import 'package:crocky/features/splash/presentation/splash_screen.dart';

Future<NavigatorState> _boot(WidgetTester tester) async {
  await tester.pumpWidget(const CrockyApp());
  // Let the splash timer fire so no timer outlives the test.
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  return tester.state<NavigatorState>(find.byType(Navigator));
}

void main() {
  testWidgets('splash hands over to onboarding after two seconds', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CrockyApp());
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Everyday essentials'), findsOneWidget);
  });

  testWidgets('unknown routes show a safe fallback', (
    WidgetTester tester,
  ) async {
    final NavigatorState navigator = await _boot(tester);
    expect(find.byType(OnboardingScreen), findsOneWidget);

    navigator.pushNamed('/definitely-not-a-route');
    await tester.pumpAndSettle();

    expect(find.text('This page does not exist'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('malformed product-list arguments fall back to Men / Summer', (
    WidgetTester tester,
  ) async {
    final NavigatorState navigator = await _boot(tester);

    navigator.pushNamed(AppRoutes.productList, arguments: <String, String>{
      'gender': 'aliens',
      'season': 'monsoon',
    });
    await tester.pumpAndSettle();

    expect(find.text('Men · Summer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('missing product ids render the unavailable state', (
    WidgetTester tester,
  ) async {
    final NavigatorState navigator = await _boot(tester);

    navigator.pushNamed(AppRoutes.productDetails, arguments: 12345);
    await tester.pumpAndSettle();

    expect(find.text('Product unavailable'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('missing order ids render the not-found state', (
    WidgetTester tester,
  ) async {
    final NavigatorState navigator = await _boot(tester);

    navigator.pushNamed(AppRoutes.orderDetails, arguments: 'CRK-0000');
    await tester.pumpAndSettle();

    expect(find.text('Order not found'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('out-of-range tab indices are clamped', (
    WidgetTester tester,
  ) async {
    final NavigatorState navigator = await _boot(tester);

    navigator.pushNamedAndRemoveUntil(
      AppRoutes.main,
      (Route<dynamic> route) => false,
      arguments: 99,
    );
    await tester.pumpAndSettle();

    final GlassNavBar bar = tester.widget<GlassNavBar>(
      find.byType(GlassNavBar),
    );
    expect(bar.selectedIndex, 4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('add-address route returns a typed Address result', (
    WidgetTester tester,
  ) async {
    final NavigatorState navigator = await _boot(tester);

    late Future<Address?> pending;
    pending = navigator.pushNamed<Address>(AppRoutes.addAddress);
    await tester.pumpAndSettle();

    expect(find.byType(AddAddressScreen), findsOneWidget);

    final Finder fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(4));
    await tester.enterText(fields.at(0), 'Zamalek');
    await tester.enterText(fields.at(1), '12 El Nil St');
    await tester.enterText(fields.at(2), 'Building 4, Apt 7');
    await tester.enterText(fields.at(3), '01012345678');

    await tester.ensureVisible(find.text('Save address'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save address'));
    await tester.pumpAndSettle();

    final Address? result = await pending;
    expect(result, isNotNull);
    expect(result!.city, 'Zamalek');
    expect(result.governorate, 'Cairo');
    expect(result.phone, '01012345678');
    expect(result.id.startsWith('addr-'), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('add-address form blocks invalid input', (
    WidgetTester tester,
  ) async {
    final NavigatorState navigator = await _boot(tester);

    navigator.pushNamed(AppRoutes.addAddress);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save address'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save address'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your city'), findsOneWidget);
    expect(find.text('Enter your street'), findsOneWidget);
    expect(find.byType(AddAddressScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
