/// Typed arguments passed through `Navigator`.
///
/// Route arguments are an untrusted boundary: any screen (or a future AI edit)
/// can push an arbitrary object. Every parser below validates the input and
/// falls back to a safe default instead of crashing or leaking data between
/// screens.
class ProductListArgs {
  const ProductListArgs({
    required this.gender,
    required this.season,
    this.category,
  });

  final String gender;
  final String season;
  final String? category;
}

abstract final class RouteArgs {
  static const ProductListArgs fallbackProductList = ProductListArgs(
    gender: 'men',
    season: 'Summer',
  );

  /// Accepts only the three known departments; everything else becomes Men.
  static String gender(String? raw) {
    switch ((raw ?? '').toLowerCase()) {
      case 'women':
        return 'women';
      case 'kids':
        return 'kids';
      default:
        return 'men';
    }
  }

  /// Accepts only Summer/Winter; everything else becomes Summer.
  static String season(String? raw) {
    return (raw ?? '').toLowerCase().startsWith('winter') ? 'Winter' : 'Summer';
  }

  static ProductListArgs productList(Object? args) {
    if (args is! ProductListArgs) {
      return fallbackProductList;
    }
    final String? category = args.category?.trim();
    return ProductListArgs(
      gender: gender(args.gender),
      season: season(args.season),
      category: category == null || category.isEmpty ? null : category,
    );
  }

  /// Product / order identifiers must be non-empty strings.
  static String id(Object? args) {
    return args is String ? args.trim() : '';
  }

  /// Bottom-navigation index, clamped to the five real tabs.
  static int tab(Object? args) {
    if (args is! int) {
      return 0;
    }
    if (args < 0) {
      return 0;
    }
    return args > 4 ? 4 : args;
  }
}
