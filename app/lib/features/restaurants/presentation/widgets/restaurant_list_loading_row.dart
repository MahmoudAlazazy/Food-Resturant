import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';

/// The row at the end of the restaurants list while the next page is on its
/// way. It sits inside the list, so the page above it stays readable.
class RestaurantListLoadingRow extends StatelessWidget {
  const RestaurantListLoadingRow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}
