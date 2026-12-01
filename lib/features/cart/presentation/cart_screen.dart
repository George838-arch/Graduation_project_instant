import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/image_placeholder.dart';
import '../../../core/widgets/quantity_selector.dart';
import '../../../core/widgets/status_badge.dart';
import '../data/mock_data.dart';

/// Cart tab. Owns its mock lines and recalculates totals on every change.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final List<CartLine> _lines = mockCartLines();
  final Set<String> _favorites = <String>{};

  bool _couponApplied = true;
  CartFulfilment _fulfilment = CartFulfilment.express;

  double get _subtotal => cartSubtotal(_lines);
  double get _discount => cartDiscount(_lines, couponApplied: _couponApplied);
  double get _shipping => _fulfilment == CartFulfilment.boutique
      ? 0
      : deliveryFeeFor(_subtotal);
  double get _total => _subtotal - _discount + _shipping;
  int get _itemCount => cartItemCount(_lines);

  bool get _freeDeliveryUnlocked =>
      _subtotal >= kFreeDeliveryThreshold || _subtotal <= 0;

  void _notify(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  void _remove(CartLine line) {
    final int index = _lines.indexOf(line);
    if (index < 0) {
      return;
    }
    setState(() => _lines.removeAt(index));
    _notify(
      '${line.product.name} removed',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          if (!mounted) {
            return;
          }
          setState(() => _lines.insert(index, line));
        },
      ),
    );
  }

  void _clear() {
    if (_lines.isEmpty) {
      return;
    }
    final List<CartLine> snapshot = List<CartLine>.of(_lines);
    setState(_lines.clear);
    _notify(
      'Bag cleared',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          if (!mounted) {
            return;
          }
          setState(() {
            _lines
              ..clear()
              ..addAll(snapshot);
          });
        },
      ),
    );
  }

  void _changeQuantity(CartLine line, int value) {
    setState(() => line.quantity = value.clamp(1, kMaxQuantityPerLine));
  }

  void _toggleFavorite(CartLine line) {
    final String key = '${line.product.id}-${line.size}';
    setState(() {
      if (!_favorites.add(key)) {
        _favorites.remove(key);
      }
    });
  }

  void _toggleCoupon() {
    setState(() => _couponApplied = !_couponApplied);
    _notify(
      _couponApplied
          ? '${kCartCoupon.code} applied · ${kCartCoupon.percent}% off'
          : 'Promo code removed',
    );
  }

  void _checkout() {
    if (_lines.isEmpty) {
      _notify('Your bag is empty.');
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.checkout);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            Flexible(
              child: Text(
                'Shopping Bag',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 8,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: AppColors.red.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.red.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                '$_itemCount',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.red,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          if (_lines.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: TextButton(
                onPressed: _clear,
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.surfaceAlt,
                  foregroundColor: AppColors.textSecondary,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  textStyle: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                child: const Text('Clear all'),
              ),
            ),
        ],
      ),
      body: _lines.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your bag is empty',
              message:
                  'Browse the catalog and add something you like. Delivery is free over EGP 2,000.',
              actionLabel: 'Start shopping',
              onAction: () =>
                  Navigator.of(context).pushNamed(AppRoutes.categories),
            )
          : ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 124),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'VAULT BAG // ${_itemCount.toString().padLeft(2, '0')} ITEMS',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.orange,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: AppColors.success.withValues(alpha: 0.6),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Reserved $kReservationWindow',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Cairo flagship order',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.headline,
                ),
                const SizedBox(height: 4),
                Text(
                  'Zamalek flagship & express doorstep courier',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmallMuted,
                ),
                const SizedBox(height: 16),
                _DeliveryProgressCard(
                  subtotal: _subtotal,
                  unlocked: _freeDeliveryUnlocked,
                ),
                const SizedBox(height: 22),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'GARMENT CURATION',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const _SwipeHint(),
                  ],
                ),
                const SizedBox(height: 12),
                for (final CartLine line in _lines) ...<Widget>[
                  _DismissibleLine(
                    line: line,
                    favorite: _favorites
                        .contains('${line.product.id}-${line.size}'),
                    onFavorite: () => _toggleFavorite(line),
                    onRemove: () => _remove(line),
                    onQuantity: (int value) => _changeQuantity(line, value),
                    onOpen: () => Navigator.of(context).pushNamed(
                      AppRoutes.productDetails,
                      arguments: line.product.id,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 8),
                Text('FULFILMENT DISPATCH', style: AppTextStyles.label),
                const SizedBox(height: 10),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (final CartFulfilment method
                          in CartFulfilment.values) ...<Widget>[
                        if (method != CartFulfilment.values.first)
                          const SizedBox(width: 10),
                        Expanded(
                          child: _FulfilmentCard(
                            method: method,
                            selected: _fulfilment == method,
                            onTap: () => setState(() => _fulfilment = method),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _CouponCard(
                  applied: _couponApplied,
                  discount: _discount,
                  onToggle: _toggleCoupon,
                ),
                const SizedBox(height: 14),
                _TotalsCard(
                  subtotal: _subtotal,
                  discount: _discount,
                  shipping: _shipping,
                  couponApplied: _couponApplied,
                  total: _total,
                  fulfilment: _fulfilment,
                ),
                const SizedBox(height: 16),
                _CheckoutCta(
                  total: _total,
                  itemCount: _itemCount,
                  onTap: _checkout,
                ),
                const SizedBox(height: 16),
                const _Footnote(
                  icon: Icons.verified_user_outlined,
                  text: 'Cash on delivery accepted at every door.',
                ),
                const _Footnote(
                  icon: Icons.swap_horiz_rounded,
                  text: '14-day hassle-free exchange at Zamalek & New Cairo.',
                ),
              ],
            ),
    );
  }
}

class _DismissibleLine extends StatelessWidget {
  const _DismissibleLine({
    required this.line,
    required this.favorite,
    required this.onFavorite,
    required this.onRemove,
    required this.onQuantity,
    required this.onOpen,
  });

  final CartLine line;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onRemove;
  final ValueChanged<int> onQuantity;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey<String>('${line.product.id}-${line.size}'),
      direction: DismissDirection.endToStart,
      onDismissed: (DismissDirection direction) => onRemove(),
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.delete_outline_rounded, color: Colors.white, size: 22),
            SizedBox(width: 8),
            Text(
              'REMOVE',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      child: _CartCard(
        line: line,
        favorite: favorite,
        onFavorite: onFavorite,
        onQuantity: onQuantity,
        onOpen: onOpen,
      ),
    );
  }
}

class _CartCard extends StatelessWidget {
  const _CartCard({
    required this.line,
    required this.favorite,
    required this.onFavorite,
    required this.onQuantity,
    required this.onOpen,
  });

  final CartLine line;
  final bool favorite;
  final VoidCallback onFavorite;
  final ValueChanged<int> onQuantity;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: 84,
                height: 104,
                child: ImagePlaceholder(
                  icon: Icons.checkroom_rounded,
                  iconSize: 28,
                  radius: 12,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            line.product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.cardTitle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: onFavorite,
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.all(2),
                            child: Icon(
                              favorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 18,
                              color: favorite
                                  ? AppColors.red
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${line.colorway} · Size ${line.size}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: <Widget>[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: line.stockNote.startsWith('Only')
                                ? AppColors.orange
                                : AppColors.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            line.stockNote,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: <Widget>[
                        Text(
                          Formatters.price(line.product.price),
                          style: AppTextStyles.price,
                        ),
                        if (line.product.oldPrice != null) ...<Widget>[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              Formatters.price(line.product.oldPrice!),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        Text('Qty', style: AppTextStyles.caption),
                        const Spacer(),
                        QuantitySelector(
                          value: line.quantity,
                          compact: true,
                          max: kMaxQuantityPerLine,
                          onChanged: onQuantity,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeliveryProgressCard extends StatelessWidget {
  const _DeliveryProgressCard({
    required this.subtotal,
    required this.unlocked,
  });

  final double subtotal;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final double remaining = kFreeDeliveryThreshold - subtotal;
    final double progress =
        (subtotal / kFreeDeliveryThreshold).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            AppColors.red.withValues(alpha: 0.10),
            AppColors.surface,
          ],
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: unlocked
              ? AppColors.success.withValues(alpha: 0.35)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.red.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.local_shipping_outlined,
                  size: 19,
                  color: AppColors.red,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Free express Cairo delivery',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      unlocked
                          ? 'Unlocked · saved EGP 60'
                          : '${Formatters.price(remaining)} to unlock',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: unlocked
                            ? AppColors.success
                            : AppColors.orange,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'EGP 2,000',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.surfaceHigh,
              valueColor: AlwaysStoppedAnimation<Color>(
                unlocked ? AppColors.success : AppColors.orange,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Delivery to Zamalek, New Cairo & Maadi in 24h.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

class _SwipeHint extends StatelessWidget {
  const _SwipeHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 9,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.swipe_left_rounded,
            size: 13,
            color: AppColors.orange,
          ),
          const SizedBox(width: 4),
          Text(
            'Swipe to remove',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FulfilmentCard extends StatelessWidget {
  const _FulfilmentCard({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final CartFulfilment method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.red.withValues(alpha: 0.12)
          : AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? AppColors.red : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    method == CartFulfilment.express
                        ? Icons.speed_rounded
                        : Icons.storefront_outlined,
                    size: 18,
                    color: selected ? AppColors.red : AppColors.orange,
                  ),
                  const Spacer(),
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    size: 16,
                    color: selected ? AppColors.red : AppColors.textMuted,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                method.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                method.detail,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 8),
              Text(
                method.priceLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.orange,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  const _CouponCard({
    required this.applied,
    required this.discount,
    required this.onToggle,
  });

  final bool applied;
  final double discount;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: applied
          ? Row(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.orange.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.confirmation_number_outlined,
                    size: 18,
                    color: AppColors.orange,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              kCartCoupon.code,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          StatusBadge(
                            label: '${kCartCoupon.percent}% OFF',
                            color: AppColors.orange,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${kCartCoupon.label} applied',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '-${Formatters.price(discount)}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.orange,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  onPressed: onToggle,
                  tooltip: 'Remove promo code',
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            )
          : Row(
              children: <Widget>[
                const Icon(
                  Icons.confirmation_number_outlined,
                  size: 18,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Have a promo code?',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall,
                  ),
                ),
                TextButton(
                  onPressed: onToggle,
                  child: const Text('Apply'),
                ),
              ],
            ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.couponApplied,
    required this.total,
    required this.fulfilment,
  });

  final double subtotal;
  final double discount;
  final double shipping;
  final bool couponApplied;
  final double total;
  final CartFulfilment fulfilment;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          _Row(
            label: 'Cart items subtotal',
            value: Formatters.price(subtotal),
          ),
          if (couponApplied) ...<Widget>[
            const SizedBox(height: 8),
            _Row(
              label: 'VIP atelier privilege (${kCartCoupon.percent}%)',
              value: '-${Formatters.price(discount)}',
              valueColor: AppColors.orange,
            ),
          ],
          const SizedBox(height: 8),
          _Row(
            label: fulfilment == CartFulfilment.boutique
                ? 'Flagship pickup'
                : 'Express Cairo shipping',
            value: shipping == 0 ? 'FREE' : Formatters.price(shipping),
            valueColor: shipping == 0 ? AppColors.success : null,
          ),
          const SizedBox(height: 8),
          _Row(
            label: 'Estimated Egyptian VAT '
                '(${(kEstimatedVatRate * 100).round()}%)',
            value: 'Included',
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Total valuation', style: AppTextStyles.label),
                    const SizedBox(height: 2),
                    Text(
                      'All customs & duties paid',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  Formatters.price(total),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: AppTextStyles.priceLarge,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmallMuted,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall.copyWith(
              color: valueColor ?? AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _CheckoutCta extends StatelessWidget {
  const _CheckoutCta({
    required this.total,
    required this.itemCount,
    required this.onTap,
  });

  final double total;
  final int itemCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: AppColors.accentGradient,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.orange.withValues(alpha: 0.35),
              blurRadius: 26,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 14, 14),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.shopping_bag_outlined,
                  size: 20,
                  color: Colors.black,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'Proceed to checkout',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.button.copyWith(
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$itemCount items · door-to-door',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.black.withValues(alpha: 0.72),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  Formatters.price(total),
                  maxLines: 1,
                  style: AppTextStyles.price.copyWith(color: Colors.black),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: Colors.black,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Footnote extends StatelessWidget {
  const _Footnote({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 15, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.caption,
            ),
          ),
        ],
      ),
    );
  }
}
