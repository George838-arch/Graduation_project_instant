import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/status_badge.dart';
import '../../cart/data/mock_data.dart';
import '../../orders/data/mock_data.dart';

/// Success screen shown after placing a mock order.
class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Order order = kOrders.first;
    final List<CartLine> lines = mockCartLines();
    final double subtotal = cartSubtotal(lines);
    final double total = subtotal + deliveryFeeFor(subtotal);

    return Scaffold(
      appBar: AppBar(title: const Text('Order confirmed')),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 18, 24, 28),
        children: <Widget>[
          Center(
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.4),
                ),
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 48,
                color: AppColors.success,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Thanks, your order is placed',
            textAlign: TextAlign.center,
            style: AppTextStyles.headline,
          ),
          const SizedBox(height: 8),
          Text(
            'We will call you to confirm the delivery window.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted,
          ),
          const SizedBox(height: 22),
          Center(
            child: StatusBadge(
              label: 'ORDER ${order.id}',
              color: AppColors.orange,
            ),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsetsDirectional.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: <Widget>[
                _InfoRow(label: 'Items', value: '${cartItemCount(lines)}'),
                const SizedBox(height: 10),
                _InfoRow(label: 'Payment', value: order.payment),
                const SizedBox(height: 10),
                _InfoRow(label: 'Fulfilment', value: order.fulfilment),
                const SizedBox(height: 10),
                _InfoRow(label: 'Address', value: order.address),
                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Total',
                        style: AppTextStyles.sectionTitle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        Formatters.price(total),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.priceLarge,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          PrimaryButton(
            label: 'Track this order',
            icon: Icons.receipt_long_outlined,
            onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
              AppRoutes.main,
              (Route<dynamic> route) => false,
              arguments: 3,
            ),
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: 'Continue shopping',
            secondary: true,
            onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
              AppRoutes.main,
              (Route<dynamic> route) => false,
              arguments: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 86,
          child: Text(label, style: AppTextStyles.caption),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTextStyles.bodySmall,
          ),
        ),
      ],
    );
  }
}
