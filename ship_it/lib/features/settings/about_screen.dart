import 'package:backstage/core/env.dart';
import 'package:backstage/features/settings/settings_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

/// Which build am I holding? Version, build number, mode, environment, host.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // A field, not a call in build(): one platform call, not one per rebuild.
  final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  static const mode = kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    // In a debug build the developer switch in Settings may override the host.
    final devHost = context.select<SettingsModel, String?>((s) => s.devHost);
    final host = Env.useFakes
        ? 'fakes (no network)'
        : kDebugMode && devHost != null
        ? '$devHost (developer override)'
        : Env.host;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info == null
              ? '…'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.confirmation_number_outlined),
                title: Text('Backstage $version'),
                subtitle: Text('$version · $mode · ${Env.name} · $host'),
              ),
              const ListTile(
                leading: Icon(Icons.build_outlined),
                title: Text('Build mode'),
                trailing: Text(mode),
              ),
              const ListTile(
                leading: Icon(Icons.layers_outlined),
                title: Text('Environment'),
                trailing: Text(Env.name),
              ),
              ListTile(
                leading: const Icon(Icons.dns_outlined),
                title: const Text('API host'),
                subtitle: Text(host),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Open-source licences'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Backstage',
                  applicationVersion: version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
