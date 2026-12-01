import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/primary_button.dart';
import '../../orders/data/mock_data.dart';
import '../data/mock_data.dart';

/// Profile tab with account shortcuts and demo settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notifications = true;

  Future<void> _logout() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Log out?'),
          content: const Text(
            'You will return to the sign-in screen. This demo has no real session.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Stay'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'Log out',
                style: TextStyle(color: AppColors.danger),
              ),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (Route<dynamic> route) => false,
      );
    }
  }

  void _showPrivacy() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Privacy'),
          content: const Text(
            'This build keeps everything in memory. There is no network client, no analytics, '
            'no storage permission and no account data leaving the device.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 124),
        children: <Widget>[
          Container(
            padding: const EdgeInsetsDirectional.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: AppColors.bannerGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.red.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.red.withValues(alpha: 0.18),
                  child: Text(
                    Formatters.initials(
                      kCurrentUser.firstName,
                      kCurrentUser.lastName,
                    ),
                    style: AppTextStyles.sectionTitle.copyWith(
                      color: AppColors.red,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        kCurrentUser.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sectionTitle,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        kCurrentUser.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        kCurrentUser.phone,
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _Stat(
                  value: '${kOrders.length}',
                  label: 'Orders',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Stat(
                  value: '${kMockAddresses.length}',
                  label: 'Addresses',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Stat(
                  value: 'Member',
                  label: 'Since ${kCurrentUser.memberSince}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('ACCOUNT', style: AppTextStyles.label),
          const SizedBox(height: 10),
          _Section(
            children: <Widget>[
              _MenuRow(
                icon: Icons.edit_outlined,
                title: 'Edit profile',
                subtitle: 'Name, email and phone',
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.editProfile),
              ),
              _MenuRow(
                icon: Icons.receipt_long_outlined,
                title: 'My orders',
                subtitle: 'Track, review or cancel',
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.orders),
              ),
              _MenuRow(
                icon: Icons.location_on_outlined,
                title: 'Addresses',
                subtitle: 'Delivery and pickup details',
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.addresses),
                showDivider: false,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('PREFERENCES', style: AppTextStyles.label),
          const SizedBox(height: 10),
          _Section(
            children: <Widget>[
              _MenuRow(
                icon: Icons.notifications_none_rounded,
                title: 'Order notifications',
                subtitle: 'Only order status updates',
                trailing: Switch(
                  value: _notifications,
                  onChanged: (bool value) =>
                      setState(() => _notifications = value),
                ),
              ),
              _MenuRow(
                icon: Icons.lock_outline_rounded,
                title: 'Privacy',
                subtitle: 'How this demo handles data',
                onTap: _showPrivacy,
                showDivider: false,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('SUPPORT', style: AppTextStyles.label),
          const SizedBox(height: 10),
          _Section(
            children: <Widget>[
              _MenuRow(
                icon: Icons.help_outline_rounded,
                title: 'Help & support',
                subtitle: 'Delivery, returns and sizing',
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Support chat is not part of this demo.')),
                ),
              ),
              _MenuRow(
                icon: Icons.info_outline_rounded,
                title: 'About Crocky',
                subtitle: 'Version 1.0.0 · UI demo',
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (BuildContext dialogContext) => AlertDialog(
                    title: const Text('Crocky'),
                    content: const Text(
                      'Clothing and general store. UI and folder architecture only, with local mock data.',
                    ),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
                showDivider: false,
              ),
            ],
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Log out',
            icon: Icons.logout_rounded,
            secondary: true,
            onPressed: _logout,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.cardTitle.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.orange,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
    this.showDivider = true,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final Widget content = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 10, 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 19, color: AppColors.orange),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing ??
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
        ],
      ),
    );

    return Column(
      children: <Widget>[
        if (onTap == null)
          content
        else
          InkWell(onTap: onTap, child: content),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}
