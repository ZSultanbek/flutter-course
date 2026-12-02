import 'package:backstage/features/artists/artist.dart';
import 'package:backstage/core/format/initials.dart';
import 'package:flutter/material.dart';

class ArtistTile extends StatelessWidget {
  const ArtistTile({super.key, required this.artist, this.onTap});

  final Artist artist;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(child: Text(initials(artist.name))),
      title: Text(artist.name),
      subtitle: Text('@${artist.username} · ${artist.address.city}'),
      trailing: Text(
        artist.stage.label,
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }
}
