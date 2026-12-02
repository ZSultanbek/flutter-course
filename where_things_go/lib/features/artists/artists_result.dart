import 'package:backstage/features/artists/artist.dart';

/// What the repository returns for the lineup: the artists, and whether they
/// came from the file cache because the network was down.
class ArtistsResult {
  const ArtistsResult(this.items, {this.fromCache = false});

  final List<Artist> items;
  final bool fromCache;
}
