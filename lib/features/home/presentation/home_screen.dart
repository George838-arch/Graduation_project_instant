import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/routes/route_args.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/image_placeholder.dart';
import '../../../core/widgets/product_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../catalog/data/mock_data.dart';
import '../../profile/data/mock_data.dart';
import '../data/mock_data.dart';

/// Storefront home tab.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Gender? _gender;
  final Set<String> _favorites = <String>{};

  void _openProducts({String season = 'Summer', String? category}) {
    Navigator.of(context).pushNamed(
      AppRoutes.productList,
      arguments: ProductListArgs(
        gender: (_gender ?? Gender.men).key,
        season: season,
        category: category,
      ),
    );
  }

  void _openProduct(Product product) {
    Navigator.of(context).pushNamed(
      AppRoutes.productDetails,
      arguments: product.id,
    );
  }

  void _toggleFavorite(String id) {
    setState(() {
      if (!_favorites.add(id)) {
        _favorites.remove(id);
      }
    });
  }

  void _quickAdd(Product product) {
    final String size = product.sizes.firstWhere(
      (String candidate) => product.isAvailable(candidate),
      orElse: () => product.sizes.first,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} · $size added to bag (demo)'),
          action: SnackBarAction(
            label: 'View bag',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.cart),
          ),
        ),
      );
  }

  void _showNotifications() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('No new notifications right now.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final List<Product> rail = homeRail(_gender);
    final List<Product> radar = streetRadarProducts();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: <Widget>[
            Text('CROCKY', style: AppTextStyles.label),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 7,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'CAI',
                style: AppTextStyles.caption.copyWith(color: AppColors.orange),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            onPressed: _showNotifications,
            tooltip: 'Notifications',
            icon: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                const Icon(Icons.notifications_none_rounded),
                PositionedDirectional(
                  top: -1,
                  end: 0,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: AppColors.orange,
                      shape: BoxShape.circle,
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AppColors.orange.withValues(alpha: 0.7),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.profile),
            borderRadius: BorderRadius.circular(20),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.surfaceAlt,
              child: Text(
                Formatters.initials(
                  kCurrentUser.firstName,
                  kCurrentUser.lastName,
                ),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.red,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 124),
        children: <Widget>[
          _LocationRow(
            onChange: () =>
                Navigator.of(context).pushNamed(AppRoutes.addresses),
          ),
          const SizedBox(height: 12),
          _SearchBar(
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.search),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: <Widget>[
                CategoryChip(
                  label: 'All',
                  selected: _gender == null,
                  onTap: () => setState(() => _gender = null),
                ),
                const SizedBox(width: 8),
                for (final Gender gender in Gender.values) ...<Widget>[
                  CategoryChip(
                    label: gender.label,
                    selected: _gender == gender,
                    onTap: () => setState(() => _gender = gender),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: kHomeTickers.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int index) {
                final HomeTicker ticker = kHomeTickers[index];
                return Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(ticker.icon, size: 14, color: ticker.color),
                      const SizedBox(width: 6),
                      Text(
                        ticker.text,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          _Hero(
            onCta: () => _openProducts(season: 'Winter'),
          ),
          const SizedBox(height: 26),
          Text(
            'FRESH FROM THE FACTORY',
            style: AppTextStyles.label.copyWith(color: AppColors.orange),
          ),
          const SizedBox(height: 4),
          SectionHeader(
            title: 'New in Cairo',
            actionLabel: 'See all',
            onAction: () => _openProducts(season: 'Winter'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 262,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: rail.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(width: 12),
              itemBuilder: (BuildContext context, int index) {
                final Product product = rail[index];
                return SizedBox(
                  width: 168,
                  child: ProductCard(
                    title: product.name,
                    price: product.price,
                    oldPrice: product.oldPrice,
                    badge: product.badge,
                    meta: '${product.category} · ${product.season}',
                    isFavorite: _favorites.contains(product.id),
                    onFavorite: () => _toggleFavorite(product.id),
                    onAdd: () => _quickAdd(product),
                    onTap: () => _openProduct(product),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          const _PickupCard(),
          const SizedBox(height: 26),
          Text(
            'CAIRO STREET RADAR',
            style: AppTextStyles.label.copyWith(color: AppColors.red),
          ),
          const SizedBox(height: 4),
          SectionHeader(
            title: 'Most wanted in Cairo',
            actionLabel: 'Browse all',
            onAction: () => Navigator.of(context).pushNamed(AppRoutes.categories),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.58,
            ),
            itemCount: radar.length,
            itemBuilder: (BuildContext context, int index) {
              final Product product = radar[index];
              return ProductCard(
                title: product.name,
                price: product.price,
                oldPrice: product.oldPrice,
                badge: product.badge ?? kQuickTags[index % kQuickTags.length],
                meta: product.gender.label,
                isFavorite: _favorites.contains(product.id),
                onFavorite: () => _toggleFavorite(product.id),
                onAdd: () => _quickAdd(product),
                onTap: () => _openProduct(product),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({required this.onChange});

  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Icon(
          Icons.location_on_rounded,
          size: 16,
          color: AppColors.red,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            kFlagshipBranch,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onChange,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 10,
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
                Text(
                  'Change',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 13,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.search_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Search hoodies, jackets, cargo pants…',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmallMuted,
                ),
              ),
              const Icon(
                Icons.tune_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onCta});

  final VoidCallback onCta;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.bannerGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.red.withValues(alpha: 0.28)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.red.withValues(alpha: 0.10),
            blurRadius: 30,
            spreadRadius: -8,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            height: 168,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                const ImagePlaceholder(
                  radius: 0,
                  icon: Icons.checkroom_rounded,
                  iconSize: 52,
                  label: 'DROP 04 · LOOKBOOK',
                ),
                PositionedDirectional(
                  top: 12,
                  start: 12,
                  child: Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.orange,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AppColors.orange.withValues(alpha: 0.45),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: Text(
                      kHomeBanner.badge,
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: _GlassIconButton(
                    icon: Icons.share_outlined,
                    tooltip: 'Share this drop',
                    onTap: () => ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('Sharing is not part of this demo.'),
                        ),
                      ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  kHomeBanner.eyebrow,
                  style: AppTextStyles.label.copyWith(color: AppColors.orange),
                ),
                const SizedBox(height: 8),
                Text(
                  kHomeBanner.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.headline,
                ),
                const SizedBox(height: 6),
                Text(
                  kHomeBanner.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmallMuted,
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _GradientCta(
                        label: kHomeBanner.cta,
                        onTap: onCta,
                      ),
                    ),
                    const SizedBox(width: 10),
                    _GlassIconButton(
                      icon: Icons.arrow_outward_rounded,
                      tooltip: 'Open winter catalog',
                      onTap: onCta,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GradientCta extends StatelessWidget {
  const _GradientCta({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: AppColors.accentGradient,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.orange.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.button.copyWith(color: Colors.black),
                  ),
                ),
                const SizedBox(width: 8),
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

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black.withValues(alpha: 0.35),
        shape: const CircleBorder(
          side: BorderSide(color: Colors.white24),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, size: 18, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _PickupCard extends StatelessWidget {
  const _PickupCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.red.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.storefront_outlined,
                  size: 20,
                  color: AppColors.red,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Express branch pickup', style: AppTextStyles.cardTitle),
                    const SizedBox(height: 2),
                    Text(
                      'Ready in about 2 hours at the Zamalek flagship.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              for (int i = 0; i < kPickupStats.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _PickupStatTile(stat: kPickupStats[i])),
              ],
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.addresses),
              child: const Text('Find nearest branch'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PickupStatTile extends StatelessWidget {
  const _PickupStatTile({required this.stat});

  final PickupStat stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 8,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          Text(
            stat.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.cardTitle.copyWith(
              color: AppColors.orange,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            stat.label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}
