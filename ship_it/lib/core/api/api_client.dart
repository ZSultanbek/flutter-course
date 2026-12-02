import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:backstage/core/api/api_exception.dart';
import 'package:http/http.dart' as http;

/// The only class that talks HTTP. Builds the Uri, applies the timeout,
/// checks the status code and decodes JSON. Every failure leaves it as an
/// [ApiException].
class ApiClient {
  /// Tests pass a `MockClient` here; that is why the client is a parameter.
  ApiClient(this._client, {this.host = 'jsonplaceholder.typicode.com'});

  /// The real network client. Used once, by main.dart, so that `package:http`
  /// stays inside core/api.
  ApiClient.live({String host = 'jsonplaceholder.typicode.com'})
    : this(http.Client(), host: host);

  final http.Client _client;
  final String host;

  static const _timeout = Duration(seconds: 10);

  Future<Object?> get(String path) =>
      _send(() => _client.get(Uri.https(host, path)));

  Future<Object?> post(String path, Map<String, Object?> body) => _send(
    () => _client.post(
      Uri.https(host, path),
      headers: const {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode(body),
    ),
  );

  Future<Object?> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(_timeout);
    } on SocketException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const TimeoutApiException();
    }
    _check(response);
    return _decode(response);
  }

  void _check(http.Response response) {
    final code = response.statusCode;
    if (code >= 200 && code < 300) return;
    if (code == 401 || code == 403) throw const UnauthorizedException();
    if (code == 404) throw const NotFoundException();
    if (code >= 500) throw ServerException(code);
    throw BadResponseException('Unexpected status $code');
  }

  Object? _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const BadResponseException('The body is not JSON');
    }
  }
}
