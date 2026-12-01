import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/routes/route_args.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/product_card.dart';
import '../data/mock_data.dart';

const List<String> _recentSearches = <String>[
  'Hoodie',
  'Linen shirt',
  'Cargo pants',
  'Kids jacket',
];

/// Local, instant product search over the mock catalog.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Product> get _results {
    final String query = _query.trim().toLowerCase();
    if (query.isEmpty) {
      return const <Product>[];
    }
    return kProducts.where((Product product) {
      return product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query) ||
          product.gender.label.toLowerCase().contains(query) ||
          product.season.toLowerCase().contains(query);
    }).toList();
  }

  void _runSearch(String value) {
    setState(() => _query = value);
  }

  void _useSuggestion(String value) {
    _controller.text = value;
    _controller.selection = TextSelection.collapsed(offset: value.length);
    FocusScope.of(context).unfocus();
    _runSearch(value);
  }

  @override
  Widget build(BuildContext context) {
    final List<Product> results = _results;
    final bool hasQuery = _query.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 10),
            child: TextField(
              controller: _controller,
              onChanged: _runSearch,
              textInputAction: TextInputAction.search,
              onSubmitted: _runSearch,
              style: AppTextStyles.body,
              cursorColor: AppColors.red,
              decoration: InputDecoration(
                hintText: 'Search products or categories',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: hasQuery
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _controller.clear();
                          _runSearch('');
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: !hasQuery
                ? ListView(
                    padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 24),
                    children: <Widget>[
                      Text('Recent searches', style: AppTextStyles.label),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          for (final String term in _recentSearches)
                            CategoryChip(
                              label: term,
                              icon: Icons.history_rounded,
                              onTap: () => _useSuggestion(term),
                            ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      Text('Browse categories', style: AppTextStyles.label),
                      const SizedBox(height: 10),
                      for (final String season in kSeasons) ...<Widget>[
                        Text(season, style: AppTextStyles.bodySmallMuted),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            for (final String category in categoriesFor(season))
                              CategoryChip(
                                label: category,
                                onTap: () => Navigator.of(context).pushNamed(
                                  AppRoutes.productList,
                                  arguments: ProductListArgs(
                                    gender: Gender.men.key,
                                    season: season,
                                    category: category,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                      ],
                      const SizedBox(height: 12),
                      Text('Popular right now', style: AppTextStyles.label),
                      const SizedBox(height: 10),
                      for (final Product product in kProducts.take(3))
                        Padding(
                          padding: const EdgeInsetsDirectional.only(bottom: 10),
                          child: _SuggestionTile(
                            product: product,
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.productDetails,
                              arguments: product.id,
                            ),
                          ),
                        ),
                    ],
                  )
                : results.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'Nothing found',
                        message:
                            'Try a shorter word, a category like “Shirts”, or browse the catalog.',
                      )
                    : Column(
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              20,
                              0,
                              20,
                              8,
                            ),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                '${results.length} results for “${_query.trim()}”',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.caption,
                              ),
                            ),
                          ),
                          Expanded(
                            child: GridView.builder(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                20,
                                0,
                                20,
                                24,
                              ),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.62,
                              ),
                              itemCount: results.length,
                              itemBuilder: (BuildContext context, int index) {
                                final Product product = results[index];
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
          ),
        ],
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(10),
          child: Row(
            children: <Widget>[
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.imagePlaceholder,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.image_outlined,
                  color: AppColors.textMuted,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.cardTitle,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${product.gender.label} · ${product.category}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
