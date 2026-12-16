/// What the map says about the point under the pin.
class PlaceAddress {
  const PlaceAddress({this.street = '', this.city = '', this.display = ''});

  final String street;
  final String city;
  final String display;

  bool get isEmpty => display.isEmpty && street.isEmpty && city.isEmpty;
}
