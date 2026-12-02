import 'package:backstage/features/artists/festival_stage.dart';

/// One act on the lineup. The JSON is a jsonplaceholder /users object:
/// the person is the artist, the company is the record label, the address is
/// the hometown and geo is where the home studio is.
class Artist {
  const Artist({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.website,
    required this.address,
    required this.label,
    required this.tagline,
  });

  final int id;
  final String name;
  final String username;
  final String email;
  final String phone;
  final String website;
  final Address address;
  final String label;
  final String tagline;

  FestivalStage get stage => stageOf(id);

  factory Artist.fromJson(Map<String, dynamic> json) {
    final company = json['company'] as Map<String, dynamic>;
    return Artist(
      id: json['id'] as int,
      name: json['name'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      website: json['website'] as String,
      address: Address.fromJson(json['address'] as Map<String, dynamic>),
      label: company['name'] as String,
      tagline: company['catchPhrase'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'username': username,
    'email': email,
    'phone': phone,
    'website': website,
    'address': address.toJson(),
    'company': {'name': label, 'catchPhrase': tagline},
  };
}

class Address {
  const Address({
    required this.street,
    required this.suite,
    required this.city,
    required this.zipcode,
    required this.geo,
  });

  final String street;
  final String suite;
  final String city;
  final String zipcode;
  final Geo geo;

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    street: json['street'] as String,
    suite: json['suite'] as String,
    city: json['city'] as String,
    zipcode: json['zipcode'] as String,
    geo: Geo.fromJson(json['geo'] as Map<String, dynamic>),
  );

  Map<String, dynamic> toJson() => {
    'street': street,
    'suite': suite,
    'city': city,
    'zipcode': zipcode,
    'geo': geo.toJson(),
  };
}

/// The API sends coordinates as strings: "lat": "-37.3159".
class Geo {
  const Geo({required this.lat, required this.lng});

  final double lat;
  final double lng;

  factory Geo.fromJson(Map<String, dynamic> json) => Geo(
    lat: double.parse(json['lat'] as String),
    lng: double.parse(json['lng'] as String),
  );

  Map<String, dynamic> toJson() => {'lat': '$lat', 'lng': '$lng'};

  /// -37.3159, 81.1496 → "37.32° S, 81.15° E".
  String get label {
    final ns = lat < 0 ? 'S' : 'N';
    final ew = lng < 0 ? 'W' : 'E';
    return '${lat.abs().toStringAsFixed(2)}° $ns, '
        '${lng.abs().toStringAsFixed(2)}° $ew';
  }
}
