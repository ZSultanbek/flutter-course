import 'dart:io';

import 'package:backstage/core/api/api_client.dart';
import 'package:backstage/core/api/api_exception.dart';
import 'package:backstage/features/artists/artist_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'artist_test.dart' show user1;

/// A repository whose every request is answered by [handler], not the network.
HttpArtistRepository repoAnswering(MockClientHandler handler) =>
    HttpArtistRepository(ApiClient(MockClient(handler)));

void main() {
  group('HttpArtistRepository maps failures', () {
    test('404 is NotFoundException', () {
      final repo = repoAnswering(
        (_) async => http.Response('{"error":"gone"}', 404),
      );

      expect(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 is ServerException', () {
      final repo = repoAnswering((_) async => http.Response('oops', 500));

      expect(repo.getById(1), throwsA(isA<ServerException>()));
    });

    test('SocketException is NoConnectionException', () {
      final repo = repoAnswering((_) => throw const SocketException('down'));

      expect(repo.getById(1), throwsA(isA<NoConnectionException>()));
    });
  });

  test('a number for lat is BadResponseException, not a crash', () {
    final broken = user1.replaceFirst('"lat": "-37.3159"', '"lat": -37.3159');
    final repo = repoAnswering((_) async => http.Response('[$broken]', 200));

    expect(repo.getAll(), throwsA(isA<BadResponseException>()));
  });
}
