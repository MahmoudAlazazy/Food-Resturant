import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/async_view.dart';
import '../../domain/entities/place.dart';
import '../state/place_providers.dart';

/// Opens the two step picker: governorate first, then the unit inside it.
Future<void> showPlacePicker(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceBar,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (BuildContext context) => const _PlacePickerSheet(),
  );
}

class _PlacePickerSheet extends ConsumerStatefulWidget {
  const _PlacePickerSheet();

  @override
  ConsumerState<_PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends ConsumerState<_PlacePickerSheet> {
  Governorate? _governorate;

  Future<void> _pick(PlaceSelection place) async {
    await ref.read(selectedPlaceProvider.notifier).choose(place);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Governorate? governorate = _governorate;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _Handle(
              title: governorate == null
                  ? 'Choose a governorate'
                  : governorate.nameFor(Localizations.localeOf(context)),
              onBack: governorate == null
                  ? null
                  : () => setState(() => _governorate = null),
            ),
            Flexible(
              child: governorate == null
                  ? _governorateList()
                  : _unitList(governorate),
            ),
          ],
        ),
      ),
    );
  }

  Widget _governorateList() {
    final AsyncValue<List<Governorate>> tree = ref.watch(locationsTreeProvider);
    return AsyncView<List<Governorate>>(
      value: tree,
      onRetry: () => ref.invalidate(locationsTreeProvider),
      builder: (List<Governorate> governorates) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        children: <Widget>[
          _Row(
            title: 'Everywhere in Egypt',
            subtitle: 'Show every restaurant',
            selected: ref.watch(selectedPlaceProvider).isEverywhere,
            onTap: () => _pick(PlaceSelection.all),
          ),
          for (final Governorate governorate in governorates)
            _Row(
              title: governorate.nameFor(Localizations.localeOf(context)),
              subtitle: '${governorate.units.length} areas',
              selected:
                  ref.watch(selectedPlaceProvider).governorateId ==
                  governorate.id,
              onTap: () => setState(() => _governorate = governorate),
            ),
        ],
      ),
    );
  }

  Widget _unitList(Governorate governorate) {
    final PlaceSelection current = ref.watch(selectedPlaceProvider);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: <Widget>[
        _Row(
          title: 'All of ${governorate.nameFor(Localizations.localeOf(context))}',
          subtitle: 'Every restaurant in the governorate',
          selected:
              current.governorateId == governorate.id && current.unitId == null,
          onTap: () => _pick(
            current.withGovernorate(
              governorate,
              label: governorate.nameFor(Localizations.localeOf(context)),
            ),
          ),
        ),
        for (final PlaceUnitType type in governorate.presentTypes) ...<Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Text(type.label, style: AppTypography.captionStrong),
          ),
          for (final PlaceUnit unit in governorate.unitsOf(type))
            _Row(
              title: unit.nameFor(Localizations.localeOf(context)),
              selected: current.unitId == unit.id,
              onTap: () => _pick(
                current
                    .withGovernorate(
                      governorate,
                      label: governorate.nameFor(Localizations.localeOf(context)),
                    )
                    .withUnit(unit, label: unit.nameFor(Localizations.localeOf(context))),
              ),
            ),
        ],
      ],
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle({required this.title, this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
      child: Row(
        children: <Widget>[
          if (onBack != null)
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_ios_new, size: 16),
              color: AppColors.textPrimary,
            ),
          Expanded(child: Text(title, style: AppTypography.sectionTitle)),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, size: 20),
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.onTap,
    this.subtitle,
    this.selected = false,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: AppTypography.listTitle.copyWith(
                      color: selected ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: AppTypography.caption),
                  ],
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, size: 20, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
