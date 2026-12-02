import 'dart:convert';
import 'dart:io';

import 'package:backstage/features/artists/artist.dart';
import 'package:path_provider/path_provider.dart';

/// The last lineup that loaded, saved as JSON in the app's documents folder.
class ArtistsCache {
  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/artists.json');
  }

  Future<void> write(List<Artist> items) async {
    final file = await _file();
    await file.writeAsString(jsonEncode([for (final a in items) a.toJson()]));
  }

  Future<List<Artist>?> read() async {
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      final list = jsonDecode(await file.readAsString()) as List<dynamic>;
      return [for (final e in list) Artist.fromJson(e as Map<String, dynamic>)];
    } on FormatException {
      return null;
    }
  }
}
