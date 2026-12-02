import 'package:backstage/core/env.dart';
import 'package:backstage/features/auth/auth_model.dart';
import 'package:backstage/features/settings/about_screen.dart';
import 'package:backstage/features/settings/settings_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            subtitle: const Text('For the night shows'),
            value: settings.dark,
            onChanged: settings.setDark,
          ),
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.developer_mode),
              title: const Text('Developer: API host'),
              subtitle: Text(settings.devHost ?? '${Env.host} (default)'),
              onTap: () => _pickHost(context, settings),
            ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () {
              context.read<AuthModel>().logout();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _pickHost(BuildContext context, SettingsModel settings) async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = TextEditingController(text: settings.devHost);
    final host = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('API host'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '10.0.2.2:8080 · empty = default',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (host == null) return;
    await settings.setDevHost(host);
    messenger.showSnackBar(
      const SnackBar(content: Text('Restart the app to use the new host')),
    );
  }
}
