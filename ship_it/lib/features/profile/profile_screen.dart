import 'dart:io';

import 'package:backstage/features/auth/auth_model.dart';
import 'package:backstage/core/format/initials.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _picker = ImagePicker();
  File? _photo;

  Future<void> _pick(ImageSource source) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await _picker.pickImage(source: source, maxWidth: 800);
      if (file == null || !mounted) return;
      setState(() => _photo = File(file.path));
    } on PlatformException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('No access: ${e.message ?? e.code}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthModel>().username ?? 'Guest';
    return Scaffold(
      appBar: AppBar(title: const Text('My pass')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          CircleAvatar(
            radius: 56,
            backgroundImage: _photo == null ? null : FileImage(_photo!),
            child: _photo == null
                ? Text(initials(name), style: const TextStyle(fontSize: 32))
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const Text('All-access · crew', textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _pick(ImageSource.camera),
            icon: const Icon(Icons.photo_camera),
            label: const Text('Take photo'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _pick(ImageSource.gallery),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Choose from gallery'),
          ),
        ],
      ),
    );
  }
}
