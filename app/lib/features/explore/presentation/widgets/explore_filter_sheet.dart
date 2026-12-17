import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/filter_pill.dart';
import '../state/explore_filters.dart';

/// The delivery-time choices the Explore filters offer, in minutes.
const List<int> kDeliveryChoices = <int>[30, 45, 60];

/// Opens the Explore filters and applies what the shopper picks.
Future<void> showExploreFilters(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
    ),
    builder: (BuildContext context) => const _ExploreFilterSheet(),
  );
}

class _ExploreFilterSheet extends ConsumerWidget {
  const _ExploreFilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int? max = ref.watch(exploreMaxDeliveryProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.lg,
          AppSpacing.screenHorizontal,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  'Filters',
                  style: AppTypography.cardTitle.copyWith(fontSize: 17),
                ),
                const Spacer(),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Delivered within',
              style: AppTypography.captionStrong.copyWith(fontSize: 13),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                FilterPill(
                  label: 'Any time',
                  selected: max == null,
                  height: 36,
                  onTap: () =>
                      ref.read(exploreMaxDeliveryProvider.notifier).clear(),
                ),
                for (final int minutes in kDeliveryChoices)
                  FilterPill(
                    label: 'Up to $minutes min',
                    selected: max == minutes,
                    height: 36,
                    onTap: () => ref
                        .read(exploreMaxDeliveryProvider.notifier)
                        .set(minutes),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadii.pillRadius,
                  ),
                ),
                child: Text(
                  'Show restaurants',
                  style: AppTypography.captionStrong.copyWith(
                    fontSize: 15,
                    color: AppColors.black,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
