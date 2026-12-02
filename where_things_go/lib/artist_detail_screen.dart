import 'package:backstage/features/artists/artist.dart';
import 'package:backstage/utils.dart';
import 'package:flutter/material.dart';

class ArtistDetailScreen extends StatelessWidget {
  const ArtistDetailScreen({super.key, required this.artist});

  final Artist artist;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final geo = artist.address.geo;
    return Scaffold(
      appBar: AppBar(title: Text(artist.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CircleAvatar(
            radius: 40,
            child: Text(initials(artist.name), style: text.headlineSmall),
          ),
          const SizedBox(height: 12),
          Text(
            '@${artist.username}',
            textAlign: TextAlign.center,
            style: text.titleMedium,
          ),
          Text(
            '“${artist.tagline}”',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.speaker),
            title: Text(artist.stage.label),
            subtitle: const Text('Stage'),
          ),
          ListTile(
            leading: const Icon(Icons.album),
            title: Text(artist.label),
            subtitle: const Text('Record label'),
          ),
          ListTile(
            leading: const Icon(Icons.location_city),
            title: Text(artist.address.city),
            subtitle: Text('Home studio · ${formatCoords(geo.lat, geo.lng)}'),
          ),
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: Text(artist.email),
            subtitle: const Text('Booking'),
          ),
          ListTile(leading: const Icon(Icons.phone), title: Text(artist.phone)),
          ListTile(
            leading: const Icon(Icons.public),
            title: Text(artist.website),
          ),
        ],
      ),
    );
  }
}
