import 'package:backstage/core/api/api_exception.dart';
import 'package:backstage/features/artists/artist.dart';
import 'package:backstage/features/artists/artist_detail_screen.dart';
import 'package:backstage/features/artists/widgets/artist_tile.dart';
import 'package:backstage/features/artists/artists_model.dart';
import 'package:backstage/features/artists/festival_stage.dart';
import 'package:backstage/features/artists/widgets/offline_banner.dart';
import 'package:backstage/features/profile/profile_screen.dart';
import 'package:backstage/features/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ArtistsScreen extends StatelessWidget {
  const ArtistsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ArtistsModel>();
    final text = Theme.of(context).textTheme;
    final visible = model.visible;

    Widget body;
    if (model.loading && model.items.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (model.error != null && model.items.isEmpty) {
      final error = model.error!;
      final title = switch (error) {
        NoConnectionException() => 'No connection',
        TimeoutApiException() => 'The festival server is slow',
        NotFoundException() => 'The lineup is gone',
        ServerException() => 'The festival server is down',
        UnauthorizedException() => 'Sign in again',
        BadResponseException() => 'Something went wrong',
      };
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48),
              const SizedBox(height: 12),
              Text(title, style: text.titleLarge),
              const SizedBox(height: 4),
              Text(error.message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: model.load,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    } else if (visible.isEmpty) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.music_off, size: 48),
            const SizedBox(height: 12),
            Text('Nobody plays here', style: text.titleMedium),
            const SizedBox(height: 4),
            const Text('Try another stage or clear the search.'),
          ],
        ),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: model.load,
        child: ListView.builder(
          itemCount: visible.length,
          itemBuilder: (context, i) => ArtistTile(
            artist: visible[i],
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ArtistDetailScreen(artist: visible[i]),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Backstage'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _book(context),
        icon: const Icon(Icons.add),
        label: const Text('Book an act'),
      ),
      body: Column(
        children: [
          if (model.fromCache) const OfflineBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text('Tonight’s lineup', style: text.headlineSmall),
                ),
                Text(
                  '${visible.length} of ${model.items.length} acts',
                  style: text.labelLarge,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: model.search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Artist or city',
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All stages'),
                  selected: model.stage == null,
                  onSelected: (_) => model.filter(null),
                ),
                for (final s in FestivalStage.values)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(s.label),
                      selected: model.stage == s,
                      onSelected: (_) => model.filter(s),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }

  Future<void> _book(BuildContext context) async {
    final model = context.read<ArtistsModel>();
    final messenger = ScaffoldMessenger.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        var value = '';
        return AlertDialog(
          title: const Text('Book an act'),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Artist name'),
            onChanged: (v) => value = v,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, value.trim()),
              child: const Text('Book'),
            ),
          ],
        );
      },
    );
    if (name == null || name.isEmpty) return;
    try {
      await model.book(
        Artist(
          id: 0,
          name: name,
          username: name.toLowerCase().replaceAll(' ', '_'),
          email: 'booking@backstage.fest',
          phone: '-',
          website: '-',
          address: const Address(
            street: '-',
            suite: '-',
            city: 'On tour',
            zipcode: '-',
            geo: Geo(lat: 0, lng: 0),
          ),
          label: 'Independent',
          tagline: 'Fresh on the lineup',
        ),
      );
      messenger.showSnackBar(SnackBar(content: Text('$name is booked')));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}
