import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/image_placeholder.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/quantity_selector.dart';
import '../../../core/widgets/status_badge.dart';
import '../data/mock_data.dart';

/// Product page with size availability, quantity and add-to-cart.
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;
  bool _favorite = false;
  String? _size;

  @override
  void initState() {
    super.initState();
    final Product? product = productById(widget.productId);
    if (product != null) {
      for (final String size in product.sizes) {
        if (product.isAvailable(size)) {
          _size = size;
          break;
        }
      }
    }
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _addToCart(Product product) {
    final String? size = _size;
    if (size == null) {
      _notify('Select an available size first.');
      return;
    }
    _notify('${product.name} · $size · ×$_quantity added to cart');
  }

  void _showSizeGuide(Product product) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Size guide'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Measurements are in cm. This item is cut for a relaxed fit.',
                style: AppTextStyles.bodySmallMuted,
              ),
              const SizedBox(height: 14),
              for (final String size in product.sizes)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 8),
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                        width: 36,
                        child: Text(
                          size,
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Chest ${82 + product.sizes.indexOf(size) * 6} · '
                          'Length ${66 + product.sizes.indexOf(size) * 3}',
                          style: AppTextStyles.bodySmallMuted,
                        ),
                      ),
                      if (!product.isAvailable(size))
                        Text(
                          'Sold out',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.red,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Got it'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Product? product = productById(widget.productId);

    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product')),
        body: EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'Product unavailable',
          message: 'This item is no longer in the catalog.',
          actionLabel: 'Back to catalog',
          onAction: () => Navigator.of(context).pushNamed(AppRoutes.categories),
        ),
      );
    }

    final double total = product.price * _quantity;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product details'),
        actions: <Widget>[
          IconButton(
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.cart),
            tooltip: 'Cart',
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.only(bottom: 24),
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 0),
            child: AspectRatio(
              aspectRatio: 1.08,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  ImagePlaceholder(
                    icon: Icons.checkroom_rounded,
                    label: product.category,
                    radius: 22,
                    iconSize: 56,
                  ),
                  PositionedDirectional(
                    top: 12,
                    start: 12,
                    child: StatusBadge(
                      label: product.season.toUpperCase(),
                      color: product.season == 'Summer'
                          ? AppColors.orange
                          : AppColors.info,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(product.name, style: AppTextStyles.headline),
                          const SizedBox(height: 6),
                          Text(
                            '${product.gender.label} · ${product.season} · ${product.category}',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => setState(() => _favorite = !_favorite),
                      tooltip: 'Save item',
                      icon: Icon(
                        _favorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color:
                            _favorite ? AppColors.red : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: AppColors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      product.rating.toStringAsFixed(1),
                      style: AppTextStyles.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '(${product.reviews} reviews)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                    ),
                    if (product.badge != null)
                      StatusBadge(label: product.badge!, color: AppColors.red),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Text(
                      Formatters.price(product.price),
                      style: AppTextStyles.priceLarge,
                    ),
                    if (product.oldPrice != null) ...<Widget>[
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          Formatters.price(product.oldPrice!),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyMuted.copyWith(
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 22),
                const Divider(),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    Text('SELECT SIZE', style: AppTextStyles.label),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _showSizeGuide(product),
                      child: const Text('Size guide'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final String size in product.sizes)
                      _SizeChip(
                        label: size,
                        selected: _size == size,
                        available: product.isAvailable(size),
                        onTap: () => setState(() => _size = size),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: <Widget>[
                    Text('QUANTITY', style: AppTextStyles.label),
                    const Spacer(),
                    QuantitySelector(
                      value: _quantity,
                      max: 9,
                      onChanged: (int value) =>
                          setState(() => _quantity = value),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'In stock — ships from the Zamalek branch',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Divider(),
                const SizedBox(height: 18),
                Text('Description', style: AppTextStyles.sectionTitle),
                const SizedBox(height: 8),
                Text(product.description, style: AppTextStyles.bodyMuted),
                const SizedBox(height: 18),
                const _DetailRow(
                  icon: Icons.local_shipping_outlined,
                  text: 'Free delivery over EGP 2,000, otherwise EGP 60.',
                ),
                const _DetailRow(
                  icon: Icons.storefront_outlined,
                  text: 'Collect from a branch in about two hours.',
                ),
                const _DetailRow(
                  icon: Icons.payments_outlined,
                  text: 'Cash on delivery only in this demo.',
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'TOTAL',
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Formatters.price(total),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.price,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: PrimaryButton(
                  label: 'Add to cart',
                  icon: Icons.add_shopping_cart_rounded,
                  onPressed: () => _addToCart(product),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SizeChip extends StatelessWidget {
  const _SizeChip({
    required this.label,
    required this.selected,
    required this.available,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool available;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color textColor = !available
        ? AppColors.textMuted
        : selected
            ? AppColors.red
            : AppColors.textPrimary;

    return Material(
      color: selected && available
          ? AppColors.red.withValues(alpha: 0.16)
          : AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected && available ? AppColors.red : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: available ? onTap : null,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 18,
            vertical: 11,
          ),
          child: Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: textColor,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              decoration:
                  available ? null : TextDecoration.lineThrough,
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: AppColors.orange),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: AppTextStyles.bodySmallMuted)),
        ],
      ),
    );
  }
}
