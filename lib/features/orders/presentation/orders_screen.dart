import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/status_badge.dart';
import '../data/mock_data.dart';

/// Orders tab with status filtering.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  OrderStatus? _filter;

  List<Order> get _orders {
    if (_filter == null) {
      return kOrders;
    }
    return kOrders
        .where((Order order) => order.status == _filter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<Order> orders = _orders;

    return Scaffold(
      appBar: AppBar(title: const Text('My orders')),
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
                  selected: _filter == null,
                  onTap: () => setState(() => _filter = null),
                ),
                const SizedBox(width: 8),
                for (final OrderStatus status in OrderStatus.values) ...<Widget>[
                  CategoryChip(
                    label: status.label,
                    selected: _filter == status,
                    onTap: () => setState(() => _filter = status),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(
            child: orders.isEmpty
                ? const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No orders here',
                    message:
                        'Orders with this status will appear here once you place one.',
                  )
                : ListView.separated(
                    padding:
                        const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 120),
                    itemCount: orders.length,
                    separatorBuilder:
                        (BuildContext context, int index) =>
                            const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int index) {
                      return _OrderCard(order: orders[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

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
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.orderDetails,
          arguments: order.id,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      order.id,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.cardTitle.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(label: order.status.label, color: order.status.color),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${order.placedOn} · ${order.itemCount} items',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 12),
              for (final OrderLine line in order.lines.take(2))
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 4),
                  child: Text(
                    '${line.name} · ${line.size} × ${line.quantity}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmallMuted,
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Total',
                      style: AppTextStyles.caption,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      Formatters.price(order.total),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.price,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
