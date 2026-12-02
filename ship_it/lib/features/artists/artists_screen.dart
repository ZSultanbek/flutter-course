import 'package:backstage/core/api/api_exception.dart';
import 'package:backstage/features/artists/artist.dart';
import 'package:backstage/features/artists/widgets/artist_list.dart';
import 'package:backstage/features/artists/widgets/empty_lineup_view.dart';
import 'package:backstage/features/artists/widgets/error_view.dart';
import 'package:backstage/features/artists/widgets/lineup_filters.dart';
import 'package:backstage/features/artists/widgets/lineup_header.dart';
import 'package:backstage/features/artists/artists_model.dart';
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
    final visible = model.visible;
    final error = model.error;

    final Widget body;
    if (model.loading && model.items.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null && model.items.isEmpty) {
      body = ErrorView(error: error, onRetry: model.load);
    } else if (visible.isEmpty) {
      body = const EmptyLineupView();
    } else {
      body = ArtistList(artists: visible, onRefresh: model.load);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Backstage'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () => _open(context, const ProfileScreen()),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _open(context, const SettingsScreen()),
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
          LineupHeader(shown: visible.length, total: model.items.length),
          LineupFilters(
            stage: model.stage,
            onStage: model.filter,
            onSearch: model.search,
          ),
          Expanded(child: body),
        ],
      ),
    );
  }

  void _open(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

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
