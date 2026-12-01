import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/mock_data.dart';

/// Registration form with local validation only.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _firstName = TextEditingController();
  final TextEditingController _lastName = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _acceptedTerms = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    final bool formOk = _formKey.currentState?.validate() ?? false;
    if (!formOk) {
      return;
    }
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the terms to continue.')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.main,
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 28),
            children: <Widget>[
              Text(
                'Join Crocky to save addresses and follow your orders.',
                style: AppTextStyles.bodyMuted,
              ),
              const SizedBox(height: 20),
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
                      autofillHints: const <String>[AutofillHints.givenName],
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
                      autofillHints: const <String>[AutofillHints.familyName],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Email',
                hint: 'you@example.com',
                controller: _email,
                validator: Validators.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.alternate_email_rounded,
                autofillHints: const <String>[AutofillHints.email],
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Phone',
                hint: '01012345678',
                controller: _phone,
                validator: Validators.phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.phone_outlined,
                autofillHints: const <String>[AutofillHints.telephoneNumber],
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Password',
                hint: kPasswordHint,
                controller: _password,
                validator: Validators.password,
                obscureText: true,
                textInputAction: TextInputAction.next,
                prefixIcon: Icons.lock_outline_rounded,
                autofillHints: const <String>[AutofillHints.newPassword],
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Confirm password',
                hint: 'Repeat your password',
                controller: _confirm,
                validator: (String? value) =>
                    Validators.confirmPassword(value, _password.text),
                obscureText: true,
                textInputAction: TextInputAction.done,
                prefixIcon: Icons.lock_reset_rounded,
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Checkbox(
                    value: _acceptedTerms,
                    onChanged: (bool? value) =>
                        setState(() => _acceptedTerms = value ?? false),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(top: 12),
                      child: Text(
                        'I agree to the store terms and privacy policy (demo copy).',
                        style: AppTextStyles.bodySmallMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Create account',
                icon: Icons.check_rounded,
                onPressed: _submit,
              ),
              const SizedBox(height: 16),
              Text(
                kAuthDisclaimer,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
