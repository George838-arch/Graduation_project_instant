import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/mock_data.dart';

/// Edits the mock profile in memory. Saving only updates this screen.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstName =
      TextEditingController(text: kCurrentUser.firstName);
  late final TextEditingController _lastName =
      TextEditingController(text: kCurrentUser.lastName);
  late final TextEditingController _email =
      TextEditingController(text: kCurrentUser.email);
  late final TextEditingController _phone =
      TextEditingController(text: kCurrentUser.phone);

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Saved locally for ${_firstName.text.trim()} — nothing is uploaded.',
          ),
        ),
      );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 24),
            children: <Widget>[
              Center(
                child: CircleAvatar(
                  radius: 38,
                  backgroundColor: AppColors.red.withValues(alpha: 0.16),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 34,
                    color: AppColors.red,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: AppTextField(
                      label: 'First name',
                      controller: _firstName,
                      validator: (String? value) =>
                          Validators.name(value, label: 'first name'),
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Last name',
                      controller: _lastName,
                      validator: (String? value) =>
                          Validators.name(value, label: 'last name'),
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Email',
                controller: _email,
                validator: Validators.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.alternate_email_rounded,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Phone',
                controller: _phone,
                validator: Validators.phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                prefixIcon: Icons.phone_outlined,
              ),
              const SizedBox(height: 24),
              Text(
                'Changes are kept in memory only and are lost when the app restarts.',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Save changes',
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
