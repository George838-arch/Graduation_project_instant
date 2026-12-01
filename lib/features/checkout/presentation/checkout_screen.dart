import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/primary_button.dart';
import '../../cart/data/mock_data.dart';
import '../../profile/data/mock_data.dart';
import '../data/mock_data.dart';

/// Address, fulfilment, payment and a read-only summary.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final List<CartLine> _lines = mockCartLines();
  Fulfilment _fulfilment = Fulfilment.delivery;
  String _branch = kPickupBranches.first;

  double get _subtotal => cartSubtotal(_lines);

  double get _delivery {
    if (_fulfilment == Fulfilment.pickup) {
      return 0;
    }
    return deliveryFeeFor(_subtotal);
  }

  double get _total => _subtotal + _delivery;

  Address get _address {
    for (final Address address in kMockAddresses) {
      if (address.isDefault) {
        return address;
      }
    }
    return kMockAddresses.first;
  }

  void _placeOrder() {
    if (_lines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty.')),
      );
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.orderConfirmation);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 20),
        children: <Widget>[
          Text('FULFILMENT', style: AppTextStyles.label),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (final Fulfilment method in Fulfilment.values) ...<Widget>[
                if (method != Fulfilment.values.first)
                  const SizedBox(width: 10),
                Expanded(
                  child: _ChoiceCard(
                    icon: method == Fulfilment.delivery
                        ? Icons.local_shipping_outlined
                        : Icons.storefront_outlined,
                    label: method.label,
                    selected: _fulfilment == method,
                    onTap: () => setState(() => _fulfilment = method),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          if (_fulfilment == Fulfilment.delivery)
            _AddressCard(address: _address)
          else
            _BranchPicker(
              selected: _branch,
              onSelected: (String value) => setState(() => _branch = value),
            ),
          const SizedBox(height: 22),
          Text('PAYMENT', style: AppTextStyles.label),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsetsDirectional.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.orange.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.payments_outlined,
                    color: AppColors.orange,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(kPaymentMethod, style: AppTextStyles.cardTitle),
                      const SizedBox(height: 2),
                      Text(
                        'Only payment method available in this demo.',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.red,
                  size: 20,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text('ORDER SUMMARY', style: AppTextStyles.label),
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
                for (final CartLine line in _lines)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 8),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '${line.product.name} · ${line.size} × ${line.quantity}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmallMuted,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          Formatters.price(line.total),
                          style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 4),
                const Divider(),
                const SizedBox(height: 10),
                _SummaryRow(
                  label: 'Subtotal',
                  value: Formatters.price(_subtotal),
                ),
                const SizedBox(height: 8),
                _SummaryRow(
                  label: _fulfilment == Fulfilment.pickup
                      ? 'Pickup'
                      : 'Delivery',
                  value: _delivery == 0 ? 'Free' : Formatters.price(_delivery),
                  valueColor: _delivery == 0 ? AppColors.success : null,
                ),
                const SizedBox(height: 12),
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
                        Formatters.price(_total),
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
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              const Icon(
                Icons.schedule_rounded,
                size: 16,
                color: AppColors.orange,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _fulfilment == Fulfilment.pickup
                      ? kPickupEstimate
                      : kDeliveryEstimate,
                  style: AppTextStyles.caption,
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 12),
          child: PrimaryButton(
            label: 'Place order',
            icon: Icons.check_circle_outline_rounded,
            onPressed: _placeOrder,
          ),
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.red.withValues(alpha: 0.14)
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
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
          child: Column(
            children: <Widget>[
              Icon(
                icon,
                size: 22,
                color: selected ? AppColors.red : AppColors.textSecondary,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? AppColors.textPrimary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.address});

  final Address address;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.location_on_outlined,
            color: AppColors.red,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${address.label} · ${address.city}',
                  style: AppTextStyles.cardTitle,
                ),
                const SizedBox(height: 3),
                Text(address.oneLine, style: AppTextStyles.caption),
                const SizedBox(height: 3),
                Text(address.phone, style: AppTextStyles.caption),
              ],
            ),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.addresses),
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }
}

class _BranchPicker extends StatelessWidget {
  const _BranchPicker({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          for (final String branch in kPickupBranches)
            InkWell(
              onTap: () => onSelected(branch),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      branch == selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      size: 19,
                      color: branch == selected
                          ? AppColors.red
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        branch,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: branch == selected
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
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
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
          child: Text(label, style: AppTextStyles.bodySmallMuted),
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
