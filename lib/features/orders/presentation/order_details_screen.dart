import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/status_badge.dart';
import '../data/mock_data.dart';

/// Detailed order view with a status timeline. Cancelling is local-only.
class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  OrderStatus? _status;

  @override
  void initState() {
    super.initState();
    _status = orderById(widget.orderId)?.status;
  }

  Future<void> _cancelOrder() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Cancel this order?'),
          content: const Text(
            'Pending orders can be cancelled. This only changes the demo state on this screen.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep order'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'Cancel order',
                style: TextStyle(color: AppColors.danger),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _status = OrderStatus.cancelled);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order cancelled (demo only).')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Order? order = orderById(widget.orderId);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order details')),
        body: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Order not found',
          message: 'This order id does not exist in the demo data.',
          actionLabel: 'Back to orders',
          onAction: () => Navigator.of(context).pushNamed(AppRoutes.orders),
        ),
      );
    }

    final OrderStatus status = _status ?? order.status;

    return Scaffold(
      appBar: AppBar(title: Text(order.id)),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 28),
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Placed ${order.placedOn}', style: AppTextStyles.caption),
                    const SizedBox(height: 4),
                    Text(
                      '${order.itemCount} items · ${Formatters.price(order.total)}',
                      style: AppTextStyles.bodySmallMuted,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(label: status.label, color: status.color),
            ],
          ),
          if (status == OrderStatus.cancelled) ...<Widget>[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsetsDirectional.all(12),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.danger.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.danger,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This order was cancelled. No payment was collected.',
                      style: AppTextStyles.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),
          Text('STATUS', style: AppTextStyles.label),
          const SizedBox(height: 12),
          _Timeline(status: status),
          const SizedBox(height: 22),
          Text('ITEMS', style: AppTextStyles.label),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsetsDirectional.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: <Widget>[
                for (final OrderLine line in order.lines)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                line.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Size ${line.size} · ×${line.quantity}',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          Formatters.price(line.total),
                          style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                const Divider(),
                const SizedBox(height: 10),
                _Row(label: 'Subtotal', value: Formatters.price(order.subtotal)),
                const SizedBox(height: 8),
                _Row(
                  label: 'Delivery',
                  value: order.delivery == 0
                      ? 'Free'
                      : Formatters.price(order.delivery),
                  valueColor:
                      order.delivery == 0 ? AppColors.success : null,
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text('Total', style: AppTextStyles.cardTitle),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        Formatters.price(order.total),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.price,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text('DELIVERY', style: AppTextStyles.label),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsetsDirectional.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: <Widget>[
                _Row(
                  label: 'Method',
                  value: order.branch == null
                      ? order.fulfilment
                      : 'Pickup · ${order.branch}',
                ),
                const SizedBox(height: 8),
                _Row(label: 'Address', value: order.address),
                const SizedBox(height: 8),
                _Row(label: 'Payment', value: order.payment),
              ],
            ),
          ),
          if (status == OrderStatus.pending) ...<Widget>[
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Cancel order',
              icon: Icons.close_rounded,
              secondary: true,
              onPressed: _cancelOrder,
            ),
          ],
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.status});

  final OrderStatus status;

  static const List<String> _steps = <String>[
    'Order placed',
    'Confirmed',
    'Shipped',
    'Delivered',
  ];

  @override
  Widget build(BuildContext context) {
    final int active = status.timelineStep;

    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < _steps.length; i++)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Column(
                  children: <Widget>[
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: i <= active ? AppColors.red : AppColors.surfaceHigh,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: i <= active ? AppColors.red : AppColors.border,
                        ),
                      ),
                      child: i <= active
                          ? const Icon(
                              Icons.check_rounded,
                              size: 11,
                              color: Colors.black,
                            )
                          : null,
                    ),
                    if (i < _steps.length - 1)
                      Container(
                        width: 2,
                        height: 28,
                        color: i < active
                            ? AppColors.red
                            : AppColors.surfaceHigh,
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      top: 0,
                      bottom: i < _steps.length - 1 ? 24 : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _steps[i],
                          style: AppTextStyles.bodySmall.copyWith(
                            color: i <= active
                                ? AppColors.textPrimary
                                : AppColors.textMuted,
                            fontWeight: i == active
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                        if (i == active)
                          Text(
                            status == OrderStatus.cancelled
                                ? 'Cancelled'
                                : 'Current step',
                            style: AppTextStyles.caption.copyWith(
                              color: status == OrderStatus.cancelled
                                  ? AppColors.danger
                                  : AppColors.orange,
                            ),
                          ),
                      ],
                    ),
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
  const _Row({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 74,
          child: Text(label, style: AppTextStyles.caption),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTextStyles.bodySmall.copyWith(
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
