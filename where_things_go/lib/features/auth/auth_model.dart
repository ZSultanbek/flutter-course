import 'dart:developer';

import 'package:backstage/core/storage/secure_store.dart';
import 'package:flutter/foundation.dart';

/// Who is signed in. The token lives in secure storage, never in prefs.
class AuthModel extends ChangeNotifier {
  AuthModel(this._store);

  final SecureStore _store;

  bool ready = false;
  String? username;

  bool get isSignedIn => username != null;

  Future<void> restore() async {
    final token = await _store.read('token');
    username = token == null ? null : await _store.read('username');
    ready = true;
    notifyListeners();
  }

  Future<void> login(String name, String password) async {
    // jsonplaceholder has no auth: the "token" is made up on the device.
    await _store.write('token', 'backstage-${name.hashCode}');
    await _store.write('username', name);
    username = name;
    log('signed in as $name', name: 'backstage.auth');
    notifyListeners();
  }

  Future<void> logout() async {
    await _store.delete('token');
    await _store.delete('username');
    username = null;
    notifyListeners();
  }
}
