import 'package:backstage/core/env.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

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
                title: Text('Version $version'),
                subtitle: Text('$version · $mode · ${Env.name} · ${Env.host}'),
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
              const ListTile(
                leading: Icon(Icons.dns_outlined),
                title: Text('API host'),
                subtitle: Text(Env.host),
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
