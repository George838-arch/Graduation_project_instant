import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/mock_data.dart';

/// Collects a new delivery address and returns it to the caller as an
/// [Address] route result.
class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _street = TextEditingController();
  final TextEditingController _building = TextEditingController();
  final TextEditingController _phone = TextEditingController();

  String _governorate = kGovernorates.first;
  String _label = 'Home';
  bool _isDefault = false;

  static const List<String> _labels = <String>['Home', 'Work', 'Other'];

  @override
  void dispose() {
    _city.dispose();
    _street.dispose();
    _building.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    final Address address = Address(
      id: 'addr-${DateTime.now().microsecondsSinceEpoch}',
      label: _label,
      governorate: _governorate,
      city: _city.text.trim(),
      street: _street.text.trim(),
      building: _building.text.trim(),
      phone: _phone.text.replaceAll(RegExp(r'[\s-]'), ''),
      isDefault: _isDefault,
    );
    Navigator.of(context).pop<Address>(address);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New address')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 24),
            children: <Widget>[
              Text('LABEL', style: AppTextStyles.label),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final String label in _labels)
                    CategoryChip(
                      label: label,
                      selected: _label == label,
                      onTap: () => setState(() => _label = label),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: _governorate,
                isExpanded: true,
                dropdownColor: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(14),
                icon: const Icon(
                  Icons.expand_more_rounded,
                  color: AppColors.textMuted,
                ),
                decoration: const InputDecoration(labelText: 'Governorate'),
                items: <DropdownMenuItem<String>>[
                  for (final String governorate in kGovernorates)
                    DropdownMenuItem<String>(
                      value: governorate,
                      child: Text(
                        governorate,
                        style: AppTextStyles.body,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (String? value) {
                  if (value != null) {
                    setState(() => _governorate = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'City / district',
                hint: 'Zamalek',
                controller: _city,
                validator: Validators.city,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.location_city_outlined,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Street',
                hint: '12 El Nil St',
                controller: _street,
                validator: Validators.street,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.signpost_outlined,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Building / apartment',
                hint: 'Building 4, Apt 7',
                controller: _building,
                validator: Validators.building,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.apartment_rounded,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Phone',
                hint: '01012345678',
                controller: _phone,
                validator: Validators.phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                prefixIcon: Icons.phone_outlined,
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Checkbox(
                    value: _isDefault,
                    onChanged: (bool? value) =>
                        setState(() => _isDefault = value ?? false),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(top: 12),
                      child: Text(
                        'Use this as my default delivery address.',
                        style: AppTextStyles.bodySmallMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Save address',
                icon: Icons.check_rounded,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
