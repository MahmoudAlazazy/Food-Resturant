/// The label the app offers for a saved address.
enum AddressLabel {
  home('Home'),
  work('Work'),
  other('Other');

  const AddressLabel(this.api);

  final String api;

  static AddressLabel fromApi(Object? raw) {
    return AddressLabel.values.firstWhere(
      (AddressLabel label) => label.api == raw,
      orElse: () => AddressLabel.other,
    );
  }
}

/// One saved place the shopper can have an order delivered to.
class Address {
  const Address({
    required this.id,
    required this.label,
    required this.line,
    required this.city,
    this.details = '',
    this.notes = '',
    this.lat,
    this.lng,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String line;
  final String city;

  /// Building, floor, apartment: what the driver needs past the street.
  final String details;
  final String notes;

  /// The point on the map. Null for an address saved before the map existed.
  final double? lat;
  final double? lng;
  final bool isDefault;

  bool get hasPoint => lat != null && lng != null;

  /// "Home · Mansoura", the line the cards lead with.
  String get title => '$label · $city';

  AddressLabel get kind => AddressLabel.fromApi(label);

  Address copyWith({bool? isDefault}) {
    return Address(
      id: id,
      label: label,
      line: line,
      city: city,
      details: details,
      notes: notes,
      lat: lat,
      lng: lng,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      line: json['line'] as String? ?? '',
      city: json['city'] as String? ?? '',
      details: json['details'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}
