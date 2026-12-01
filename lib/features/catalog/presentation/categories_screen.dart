import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/routes/route_args.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/category_chip.dart';
import '../data/mock_data.dart';

/// Department browser: Men / Women / Kids, split into Summer and Winter.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 120),
        children: <Widget>[
          Text(
            'Pick a department, then a category. Sizes and stock are shown on every product.',
            style: AppTextStyles.bodySmallMuted,
          ),
          const SizedBox(height: 18),
          for (final Gender gender in Gender.values)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 14),
              child: _DepartmentCard(gender: gender),
            ),
        ],
      ),
    );
  }
}

class _DepartmentCard extends StatelessWidget {
  const _DepartmentCard({required this.gender});

  final Gender gender;

  void _open(BuildContext context, {String season = 'Summer', String? category}) {
    Navigator.of(context).pushNamed(
      AppRoutes.productList,
      arguments: ProductListArgs(
        gender: gender.key,
        season: season,
        category: category,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int count = productsFor(gender: gender).length;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InkWell(
            onTap: () => _open(context),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.red.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      gender == Gender.men
                          ? Icons.man_rounded
                          : gender == Gender.women
                              ? Icons.woman_rounded
                              : Icons.child_care_rounded,
                      color: AppColors.red,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(gender.label, style: AppTextStyles.sectionTitle),
                        const SizedBox(height: 2),
                        Text('$count items', style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final String season in kSeasons)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(
                              season == 'Summer'
                                  ? Icons.wb_sunny_outlined
                                  : Icons.ac_unit_rounded,
                              size: 14,
                              color: season == 'Summer'
                                  ? AppColors.orange
                                  : AppColors.info,
                            ),
                            const SizedBox(width: 6),
                            Text(season.toUpperCase(), style: AppTextStyles.label),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            for (final String category
                                in categoriesFor(season))
                              CategoryChip(
                                label: category,
                                onTap: () => _open(
                                  context,
                                  season: season,
                                  category: category,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
