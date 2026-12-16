/// A promotional card shown in the exclusive offers carousel.
class Offer {
  const Offer({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.image,
  });

  final String id;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final String image;
}
