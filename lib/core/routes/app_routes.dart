/// Every navigation target used by the app.
///
/// Screens never build route strings by hand. All navigation goes through
/// these constants, which keeps routing predictable and auditable.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';

  /// Main shell with the five bottom-navigation tabs.
  static const String main = '/home';

  static const String categories = '/categories';
  static const String productList = '/products';
  static const String productDetails = '/product-details';
  static const String search = '/search';

  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderConfirmation = '/order-confirmation';

  static const String orders = '/orders';
  static const String orderDetails = '/order-details';

  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String addresses = '/profile/addresses';
  static const String addAddress = '/profile/addresses/new';
}
