/// Product screen measurements, in logical pixels, taken from the reference
/// design (docs/screens/13-product-detail.png, a 390x844 phone).
abstract final class ProductLayout {
  /// The hero photo on the reference screen.
  static const double heroHeight = 383;

  /// How far the hero may give up height on a short viewport before the
  /// screen is allowed to scroll instead.
  static const double minHeroHeight = 300;

  /// Everything the screen stacks under the hero, down to the gap above the
  /// add bar: the badge and rating row, the name, the restaurant row, the
  /// preparation card, the portion row and its heading.
  ///
  /// The reference leaves 32 logical pixels between the portion row and the
  /// add bar. Subtracting this from the scroll viewport is what keeps the
  /// portion row clear of the bar on phones shorter than the reference.
  static const double bodyBelowHero = 385;
}
