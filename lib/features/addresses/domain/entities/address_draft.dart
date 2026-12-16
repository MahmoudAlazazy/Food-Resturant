/// What the add address form collects, before the API gives it an id.
class AddressDraft {
  const AddressDraft({
    required this.label,
    required this.line,
    required this.city,
    this.details = '',
    this.notes = '',
    this.lat,
    this.lng,
  });

  final String label;
  final String line;
  final String city;
  final String details;
  final String notes;
  final double? lat;
  final double? lng;

  Map<String, dynamic> toJson() {
    final bool hasPoint = lat != null && lng != null;
    return <String, dynamic>{
      'label': label,
      'line': line,
      'city': city,
      'details': details,
      'notes': notes,
      if (hasPoint) 'lat': lat,
      if (hasPoint) 'lng': lng,
    };
  }
}
