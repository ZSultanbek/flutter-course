import 'package:backstage/features/artists/artist.dart';
import 'package:backstage/features/artists/artist_detail_screen.dart';
import 'package:backstage/features/artists/widgets/artist_tile.dart';
import 'package:flutter/material.dart';

/// The lineup itself: pull to refresh, tap an act to open it.
class ArtistList extends StatelessWidget {
  const ArtistList({super.key, required this.artists, required this.onRefresh});

  final List<Artist> artists;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        itemCount: artists.length,
        itemBuilder: (context, i) => ArtistTile(
          artist: artists[i],
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ArtistDetailScreen(artist: artists[i]),
            ),
          ),
        ),
      ),
    );
  }
}
