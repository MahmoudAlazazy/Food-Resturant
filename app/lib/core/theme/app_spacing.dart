import 'package:material_ui/material_ui.dart';

/// Spacing, radius and fixed size tokens shared by every screen.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  static const double screenHorizontal = 18;

  static const EdgeInsets screen = EdgeInsets.symmetric(
    horizontal: screenHorizontal,
  );
}

abstract final class AppRadii {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double pill = 100;

  static const BorderRadius xsRadius = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdRadius = BorderRadius.all(Radius.circular(md));
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius tile = BorderRadius.all(Radius.circular(md));
  static const BorderRadius xlRadius = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillRadius = BorderRadius.all(
    Radius.circular(pill),
  );
}

abstract final class AppSizes {
  static const double bottomNavHeight = 64;

  /// Space a scrolling tab keeps clear at its foot so the last row can be
  /// scrolled out from under the floating nav: the bar itself, its own bottom
  /// gap, and a breath of air above it.
  static const double bottomNavClearance = bottomNavHeight + 30;
  static const double navIcon = 22;
  static const double iconButton = 44;
  static const double smallIconButton = 40;
  static const double searchFieldHeight = 46;
  static const double primaryButtonHeight = 52;
  static const double sectionGap = 22;
}
