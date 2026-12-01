import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crocky/core/theme/app_theme.dart';
import 'package:crocky/features/auth/presentation/forgot_password_screen.dart';
import 'package:crocky/features/auth/presentation/login_screen.dart';
import 'package:crocky/features/auth/presentation/signup_screen.dart';
import 'package:crocky/features/cart/presentation/cart_screen.dart';
import 'package:crocky/features/catalog/data/mock_data.dart';
import 'package:crocky/features/catalog/presentation/categories_screen.dart';
import 'package:crocky/features/catalog/presentation/product_details_screen.dart';
import 'package:crocky/features/catalog/presentation/product_list_screen.dart';
import 'package:crocky/features/catalog/presentation/search_screen.dart';
import 'package:crocky/features/checkout/presentation/checkout_screen.dart';
import 'package:crocky/features/checkout/presentation/order_confirmation_screen.dart';
import 'package:crocky/features/home/presentation/home_screen.dart';
import 'package:crocky/features/home/presentation/main_shell_screen.dart';
import 'package:crocky/features/onboarding/presentation/onboarding_screen.dart';
import 'package:crocky/features/orders/presentation/order_details_screen.dart';
import 'package:crocky/features/orders/presentation/orders_screen.dart';
import 'package:crocky/features/profile/presentation/add_address_screen.dart';
import 'package:crocky/features/profile/presentation/addresses_screen.dart';
import 'package:crocky/features/profile/presentation/edit_profile_screen.dart';
import 'package:crocky/features/profile/presentation/profile_screen.dart';

/// Tests render with a square fallback font unless the shipped font is loaded,
/// which would exaggerate text widths. Load the real family for layout checks.
Future<void> _loadFonts() async {
  const Map<String, String> fonts = <String, String>{
    'Roboto': 'assets/fonts/Roboto-Regular.ttf',
  };
  for (final MapEntry<String, String> entry in fonts.entries) {
    final Uint8List bytes = File(entry.value).readAsBytesSync();
    final FontLoader loader = FontLoader(entry.key)
      ..addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    await loader.load();
  }
}

const Map<String, Widget> _screens = <String, Widget>{
  'onboarding': OnboardingScreen(),
  'login': LoginScreen(),
  'signup': SignupScreen(),
  'forgot password': ForgotPasswordScreen(),
  'main shell': MainShellScreen(),
  'home': HomeScreen(),
  'categories': CategoriesScreen(),
  'product list': ProductListScreen(
    gender: Gender.men,
    season: 'Winter',
  ),
  'product list (empty filter base)': ProductListScreen(
    gender: Gender.kids,
    season: 'Summer',
    category: 'T-Shirts',
  ),
  'product details': ProductDetailsScreen(productId: 'm-hoodie-01'),
  'product details (sold-out size)': ProductDetailsScreen(
    productId: 'w-pants-02',
  ),
  'search': SearchScreen(),
  'cart': CartScreen(),
  'checkout': CheckoutScreen(),
  'order confirmation': OrderConfirmationScreen(),
  'orders': OrdersScreen(),
  'order details': OrderDetailsScreen(orderId: 'CRK-1042'),
  'profile': ProfileScreen(),
  'edit profile': EditProfileScreen(),
  'addresses': AddressesScreen(),
  'add address': AddAddressScreen(),
};

Future<void> _pumpAt(
  WidgetTester tester,
  Widget screen,
  Size size,
) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: screen,
    ),
  );
  await tester.pump(const Duration(milliseconds: 350));

  final Object? error = tester.takeException();
  if (error is FlutterError) {
    debugPrint(error.toStringDeep());
  }
  expect(error, isNull, reason: 'Layout must not throw or overflow');
}

void main() {
  setUpAll(_loadFonts);

  for (final MapEntry<String, Widget> entry in _screens.entries) {
    testWidgets('${entry.key} lays out at 360x740', (
      WidgetTester tester,
    ) async {
      await _pumpAt(tester, entry.value, const Size(360, 740));
    });

    testWidgets('${entry.key} lays out at 320x600', (
      WidgetTester tester,
    ) async {
      await _pumpAt(tester, entry.value, const Size(320, 600));
    });
  }
}
