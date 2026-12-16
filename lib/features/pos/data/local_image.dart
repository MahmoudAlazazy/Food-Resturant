/// A file the owner picked in the browser. It is previewed locally only:
/// the catalog API stores an image URL, never binary uploads.
class LocalImage {
  const LocalImage({
    required this.name,
    required this.dataUrl,
    required this.size,
  });
  final String name;
  final String dataUrl;
  final int size;
}
