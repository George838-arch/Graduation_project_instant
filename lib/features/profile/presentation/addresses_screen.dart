import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/status_badge.dart';
import '../data/mock_data.dart';

/// Saved delivery addresses, editable in memory.
class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  final List<Address> _addresses = <Address>[...kMockAddresses];

  Future<void> _addAddress() async {
    final Address? created =
        await Navigator.of(context).pushNamed<Address>(AppRoutes.addAddress);
    if (!mounted || created == null) {
      return;
    }
    setState(() {
      if (created.isDefault) {
        for (int i = 0; i < _addresses.length; i++) {
          _addresses[i] = _addresses[i].copyWith(isDefault: false);
        }
      }
      _addresses.add(created);
    });
  }

  void _makeDefault(Address address) {
    setState(() {
      for (int i = 0; i < _addresses.length; i++) {
        _addresses[i] = _addresses[i].copyWith(
          isDefault: _addresses[i].id == address.id,
        );
      }
    });
  }

  void _remove(Address address) {
    setState(() {
      _addresses.removeWhere((Address item) => item.id == address.id);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${address.label} address removed')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Addresses')),
      body: _addresses.isEmpty
          ? EmptyState(
              icon: Icons.location_off_outlined,
              title: 'No addresses saved',
              message:
                  'Add an address to speed up checkout. You can still collect from a branch.',
              actionLabel: 'Add address',
              onAction: _addAddress,
            )
          : ListView.separated(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 24),
              itemCount: _addresses.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(height: 12),
              itemBuilder: (BuildContext context, int index) {
                final Address address = _addresses[index];
                return _AddressTile(
                  address: address,
                  onMakeDefault: () => _makeDefault(address),
                  onRemove: () => _remove(address),
                );
              },
            ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 12),
          child: PrimaryButton(
            label: 'Add new address',
            icon: Icons.add_rounded,
            onPressed: _addAddress,
          ),
        ),
      ),
    );
  }
}

class _AddressTile extends StatelessWidget {
  const _AddressTile({
    required this.address,
    required this.onMakeDefault,
    required this.onRemove,
  });

  final Address address;
  final VoidCallback onMakeDefault;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: address.isDefault
              ? AppColors.red.withValues(alpha: 0.5)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                address.isDefault
                    ? Icons.location_on_rounded
                    : Icons.location_on_outlined,
                size: 19,
                color: address.isDefault ? AppColors.red : AppColors.textMuted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  address.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle,
                ),
              ),
              if (address.isDefault) ...<Widget>[
                const SizedBox(width: 8),
                const StatusBadge(label: 'Default', color: AppColors.red),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(address.oneLine, style: AppTextStyles.bodySmallMuted),
          const SizedBox(height: 4),
          Text(address.phone, style: AppTextStyles.caption),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: TextButton.icon(
                  onPressed: address.isDefault ? null : onMakeDefault,
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 17),
                  label: Text(
                    address.isDefault ? 'Default address' : 'Set as default',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.orange,
                    disabledForegroundColor: AppColors.textMuted,
                    alignment: AlignmentDirectional.centerStart,
                    padding: EdgeInsets.zero,
                  ),
                ),
              ),
              IconButton(
                onPressed: onRemove,
                tooltip: 'Remove address',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
