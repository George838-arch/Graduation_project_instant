import 'package:flutter/material.dart';

import 'core/routes/app_routes.dart';
import 'core/routes/route_args.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_text_styles.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/empty_state.dart';
import 'features/auth/presentation/forgot_password_screen.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/signup_screen.dart';
import 'features/cart/presentation/cart_screen.dart';
import 'features/catalog/data/mock_data.dart';
import 'features/catalog/presentation/categories_screen.dart';
import 'features/catalog/presentation/product_details_screen.dart';
import 'features/catalog/presentation/product_list_screen.dart';
import 'features/catalog/presentation/search_screen.dart';
import 'features/checkout/presentation/checkout_screen.dart';
import 'features/checkout/presentation/order_confirmation_screen.dart';
import 'features/home/presentation/main_shell_screen.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';
import 'features/orders/presentation/order_details_screen.dart';
import 'features/orders/presentation/orders_screen.dart';
import 'features/profile/data/mock_data.dart';
import 'features/profile/presentation/add_address_screen.dart';
import 'features/profile/presentation/addresses_screen.dart';
import 'features/profile/presentation/edit_profile_screen.dart';
import 'features/profile/presentation/profile_screen.dart';
import 'features/splash/presentation/splash_screen.dart';

/// Root widget: one theme, one route table, one fallback.
class CrockyApp extends StatelessWidget {
  const CrockyApp({super.key});

  /// Routes that take no arguments.
  static final Map<String, WidgetBuilder> _staticRoutes =
      <String, WidgetBuilder>{
    AppRoutes.splash: (BuildContext context) => const SplashScreen(),
    AppRoutes.onboarding: (BuildContext context) => const OnboardingScreen(),
    AppRoutes.login: (BuildContext context) => const LoginScreen(),
    AppRoutes.signup: (BuildContext context) => const SignupScreen(),
    AppRoutes.forgotPassword: (BuildContext context) =>
        const ForgotPasswordScreen(),
    AppRoutes.categories: (BuildContext context) => const CategoriesScreen(),
    AppRoutes.search: (BuildContext context) => const SearchScreen(),
    AppRoutes.cart: (BuildContext context) => const CartScreen(),
    AppRoutes.checkout: (BuildContext context) => const CheckoutScreen(),
    AppRoutes.orderConfirmation: (BuildContext context) =>
        const OrderConfirmationScreen(),
    AppRoutes.orders: (BuildContext context) => const OrdersScreen(),
    AppRoutes.profile: (BuildContext context) => const ProfileScreen(),
    AppRoutes.editProfile: (BuildContext context) => const EditProfileScreen(),
    AppRoutes.addresses: (BuildContext context) => const AddressesScreen(),
  };

  /// Routes that need a validated argument. Every parser lives in
  /// [RouteArgs] so a malformed push can never crash a screen or leak state.
  static Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.main:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (BuildContext context) =>
              MainShellScreen(initialIndex: RouteArgs.tab(settings.arguments)),
        );
      case AppRoutes.productList:
        final ProductListArgs args = RouteArgs.productList(settings.arguments);
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (BuildContext context) => ProductListScreen(
            gender: GenderX.fromKey(args.gender),
            season: args.season,
            category: args.category,
          ),
        );
      case AppRoutes.productDetails:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (BuildContext context) => ProductDetailsScreen(
            productId: RouteArgs.id(settings.arguments),
          ),
        );
      case AppRoutes.orderDetails:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (BuildContext context) => OrderDetailsScreen(
            orderId: RouteArgs.id(settings.arguments),
          ),
        );
      case AppRoutes.addAddress:
        // Typed route: the caller awaits an [Address] result.
        return MaterialPageRoute<Address>(
          settings: settings,
          builder: (BuildContext context) => const AddAddressScreen(),
        );
    }
    return null;
  }

  static Route<dynamic> _onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Page not found')),
        body: EmptyState(
          icon: Icons.explore_off_outlined,
          title: 'This page does not exist',
          message:
              'The link you followed is not part of Crocky. You can head back to the home screen.',
          actionLabel: 'Go to home',
          onAction: () => Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.main,
            (Route<dynamic> route) => false,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crocky',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      initialRoute: AppRoutes.splash,
      routes: _staticRoutes,
      onGenerateRoute: _onGenerateRoute,
      onUnknownRoute: _onUnknownRoute,
      builder: (BuildContext context, Widget? child) {
        // Keep text scaling reasonable so layouts stay intact.
        final MediaQueryData media = MediaQuery.of(context);
        final double scale = media.textScaler
            .scale(14)
            .clamp(11.0, 20.0) /
            14.0;
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(scale),
          ),
          child: DefaultTextStyle(
            style: AppTextStyles.body.copyWith(
              color: AppColors.textPrimary,
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
