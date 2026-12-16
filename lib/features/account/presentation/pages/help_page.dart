import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_back_button.dart';

/// Frequently asked questions.
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  static const List<(String, String)> _questions = <(String, String)>[
    (
      'How long does delivery take?',
      'Most orders arrive in 25 to 40 minutes, depending on the restaurant '
          'and the time of day.',
    ),
    (
      'Can I change an order after placing it?',
      'You can change an order until the restaurant accepts it. After that, '
          'contact support and we will help.',
    ),
    (
      'How do I pay?',
      'With a saved card or in cash when the order arrives. You choose at '
          'checkout.',
    ),
    (
      'Where do you deliver?',
      'Across Algiers. More cities are coming.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: <Widget>[
                  AppBackButton(onTap: () => Navigator.of(context).pop()),
                  const Expanded(
                    child: Text(
                      AppStrings.helpTitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.screenTitle,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.xl,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xxl,
                ),
                children: <Widget>[
                  for (final (String question, String answer) in _questions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadii.card,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(question, style: AppTypography.bodyStrong),
                            const SizedBox(height: AppSpacing.xs),
                            Text(answer, style: AppTypography.body),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
