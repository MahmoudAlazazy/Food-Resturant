/// A file the owner picked in the browser. The bytes go straight to the API
/// upload endpoint; nothing is kept after the page closes.
class LocalImage {
  const LocalImage({
    required this.name,
    required this.bytes,
    required this.mimeType,
  });
  final String name;
  final List<int> bytes;
  final String mimeType;
}
