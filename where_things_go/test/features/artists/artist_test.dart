import 'dart:convert';

import 'package:backstage/features/artists/artist.dart';
import 'package:flutter_test/flutter_test.dart';

/// jsonplaceholder.typicode.com/users/1, pasted as it comes from the server.
const user1 = '''
{
  "id": 1,
  "name": "Leanne Graham",
  "username": "Bret",
  "email": "Sincere@april.biz",
  "address": {
    "street": "Kulas Light",
    "suite": "Apt. 556",
    "city": "Gwenborough",
    "zipcode": "92998-3874",
    "geo": { "lat": "-37.3159", "lng": "81.1496" }
  },
  "phone": "1-770-736-8031 x56442",
  "website": "hildegard.org",
  "company": {
    "name": "Romaguera-Crona",
    "catchPhrase": "Multi-layered client-server neural-net",
    "bs": "harness real-time e-markets"
  }
}
''';

void main() {
  group('Artist.fromJson', () {
    test('parses the real JSON of user 1', () {
      final json = jsonDecode(user1) as Map<String, dynamic>;

      final artist = Artist.fromJson(json);

      expect(artist.name, 'Leanne Graham');
      expect(artist.address.city, 'Gwenborough');
      expect(artist.address.geo.lat, -37.3159);
      expect(artist.address.geo.lat, isA<double>());
    });

    test('a string id is a TypeError: the cast is a claim', () {
      final json = jsonDecode(
        user1.replaceFirst('"id": 1', '"id": "1"'),
      ) as Map<String, dynamic>;

      expect(() => Artist.fromJson(json), throwsA(isA<TypeError>()));
    });
  });

  test('the planted bug: a number where the contract says a string', () {
    final json = {'lat': -37.3159, 'lng': '81.1496'};

    expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()));
  });
}
