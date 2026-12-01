import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../catalog/data/mock_data.dart';

/// Home-specific copy and curated lists.
class HomeBanner {
  const HomeBanner({
    required this.eyebrow,
    required this.badge,
    required this.title,
    required this.body,
    required this.cta,
  });

  final String eyebrow;
  final String badge;
  final String title;
  final String body;
  final String cta;
}

const HomeBanner kHomeBanner = HomeBanner(
  eyebrow: 'WINTER 2026 / DROP 04',
  badge: 'VIP 15% OFF',
  title: 'Cairo Vault: layers built for the city',
  body:
      'Heavy fleece, puffers and knits cut for Cairo nights. Free delivery over EGP 2,000.',
  cta: 'Shop the drop',
);

const String kFlagshipBranch = 'Zamalek flagship · Open until 12 AM';

class HomeTicker {
  const HomeTicker({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;
}

const List<HomeTicker> kHomeTickers = <HomeTicker>[
  HomeTicker(
    icon: Icons.local_shipping_outlined,
    text: 'Free delivery over EGP 2,000',
    color: AppColors.orange,
  ),
  HomeTicker(
    icon: Icons.confirmation_number_outlined,
    text: 'Extra 15% off with CROCKY15',
    color: AppColors.red,
  ),
  HomeTicker(
    icon: Icons.storefront_outlined,
    text: '2-hour branch pickup',
    color: AppColors.info,
  ),
];

class PickupStat {
  const PickupStat({required this.value, required this.label});

  final String value;
  final String label;
}

const List<PickupStat> kPickupStats = <PickupStat>[
  PickupStat(value: '2h', label: 'Average prep'),
  PickupStat(value: '4', label: 'Cairo pickup points'),
  PickupStat(value: '10–12', label: 'Open hours'),
];

const List<String> kQuickTags = <String>[
  'Most wanted',
  'Restocked',
  'Limited run',
  'Cairo pick',
];

/// Featured items for the street-radar grid.
List<Product> featuredFor(Gender? gender) {
  final Iterable<Product> pool = gender == null
      ? kProducts.where(
          (Product product) => product.gender == Gender.men,
        )
      : kProducts.where((Product product) => product.gender == gender);
  return pool.take(4).toList();
}

/// Tall cards in the "New in Cairo" rail.
List<Product> homeRail(Gender? gender) {
  final List<Product> pool = gender == null
      ? kProducts.reversed.toList()
      : kProducts
          .where((Product product) => product.gender == gender)
          .toList()
          .reversed
          .toList();
  return pool.take(5).toList();
}

/// Hand-picked products for the "Most wanted" grid.
List<Product> streetRadarProducts() {
  const List<String> ids = <String>[
    'm-jacket-01',
    'm-hoodie-01',
    'w-jacket-01',
    'k-hoodie-01',
  ];
  return ids
      .map((String id) => productById(id))
      .whereType<Product>()
      .toList();
}
