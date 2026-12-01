import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/product_card.dart';
import '../data/mock_data.dart';

enum _SortMode { featured, priceLow, priceHigh, rating }

extension _SortModeX on _SortMode {
  String get label {
    switch (this) {
      case _SortMode.featured:
        return 'Featured';
      case _SortMode.priceLow:
        return 'Price: low to high';
      case _SortMode.priceHigh:
        return 'Price: high to low';
      case _SortMode.rating:
        return 'Top rated';
    }
  }
}

/// Filterable grid for one department + season.
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({
    super.key,
    required this.gender,
    required this.season,
    this.category,
  });

  final Gender gender;
  final String season;
  final String? category;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  static const double _maxPrice = 3000;

  String? _category;
  _SortMode _sort = _SortMode.featured;
  RangeValues _price = const RangeValues(0, _maxPrice);
  bool _inStockOnly = false;

  @override
  void initState() {
    super.initState();
    _category = widget.category;
  }

  List<String> get _categories => categoriesFor(widget.season);

  int get _activeFilters {
    int count = 0;
    if (_inStockOnly) {
      count++;
    }
    if (_price.start > 0 || _price.end < _maxPrice) {
      count++;
    }
    return count;
  }

  List<Product> get _visibleProducts {
    final List<Product> list = productsFor(
      gender: widget.gender,
      season: widget.season,
      category: _category,
    ).where((Product product) {
      if (product.price < _price.start || product.price > _price.end) {
        return false;
      }
      if (_inStockOnly &&
          product.outOfStockSizes.length >= product.sizes.length) {
        return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case _SortMode.featured:
        break;
      case _SortMode.priceLow:
        list.sort((Product a, Product b) => a.price.compareTo(b.price));
      case _SortMode.priceHigh:
        list.sort((Product a, Product b) => b.price.compareTo(a.price));
      case _SortMode.rating:
        list.sort((Product a, Product b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  void _resetFilters() {
    setState(() {
      _price = const RangeValues(0, _maxPrice);
      _inStockOnly = false;
      _category = widget.category;
    });
  }

  Future<void> _openSort() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Sort by', style: AppTextStyles.sectionTitle),
                const SizedBox(height: 8),
                for (final _SortMode mode in _SortMode.values)
                  InkWell(
                    onTap: () {
                      setState(() => _sort = mode);
                      Navigator.of(sheetContext).pop();
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        vertical: 13,
                        horizontal: 4,
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            mode == _sort
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            size: 19,
                            color: mode == _sort
                                ? AppColors.red
                                : AppColors.textMuted,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              mode.label,
                              style: AppTextStyles.body.copyWith(
                                color: mode == _sort
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openFilters() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            void refresh(VoidCallback change) {
              setState(change);
              setSheetState(() {});
            }

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Filters',
                            style: AppTextStyles.sectionTitle,
                          ),
                        ),
                        TextButton(
                          onPressed: () => refresh(_resetFilters),
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Price', style: AppTextStyles.label),
                    RangeSlider(
                      values: _price,
                      min: 0,
                      max: _maxPrice,
                      divisions: 30,
                      activeColor: AppColors.red,
                      inactiveColor: AppColors.surfaceHigh,
                      onChanged: (RangeValues values) =>
                          refresh(() => _price = values),
                    ),
                    Text(
                      'EGP ${_price.start.round()} – EGP ${_price.end.round()}',
                      style: AppTextStyles.bodySmallMuted,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text('In stock only', style: AppTextStyles.body),
                              const SizedBox(height: 2),
                              Text(
                                'Hide items sold out in every size',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Switch(
                          value: _inStockOnly,
                          onChanged: (bool value) =>
                              refresh(() => _inStockOnly = value),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: 'Show ${_visibleProducts.length} products',
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Product> products = _visibleProducts;
    final String title = _category ?? '${widget.gender.label} · ${widget.season}';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: <Widget>[
          IconButton(
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.search),
            tooltip: 'Search',
            icon: const Icon(Icons.search_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: <Widget>[
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 0),
              children: <Widget>[
                CategoryChip(
                  label: 'All',
                  selected: _category == null,
                  onTap: () => setState(() => _category = null),
                ),
                const SizedBox(width: 8),
                for (final String category in _categories) ...<Widget>[
                  CategoryChip(
                    label: category,
                    selected: _category == category,
                    onTap: () => setState(() => _category = category),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '${products.length} products',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                ),
                TextButton.icon(
                  onPressed: _openSort,
                  icon: const Icon(Icons.swap_vert_rounded, size: 18),
                  label: Text(
                    _sort.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    textStyle: AppTextStyles.bodySmall,
                  ),
                ),
                IconButton(
                  onPressed: _openFilters,
                  tooltip: 'Filters',
                  icon: Badge(
                    isLabelVisible: _activeFilters > 0,
                    backgroundColor: AppColors.red,
                    textColor: Colors.black,
                    label: Text('$_activeFilters'),
                    child: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: products.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No products match',
                    message:
                        'Widen the price range or clear the filters to see more items.',
                    actionLabel: 'Clear filters',
                    onAction: _resetFilters,
                  )
                : GridView.builder(
                    padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 24),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.62,
                    ),
                    itemCount: products.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Product product = products[index];
                      return ProductCard(
                        title: product.name,
                        price: product.price,
                        oldPrice: product.oldPrice,
                        badge: product.badge,
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRoutes.productDetails,
                          arguments: product.id,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
