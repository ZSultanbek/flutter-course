import 'package:flutter/material.dart';
import 'package:warmup3_track_form/validators.dart';

/// Warm-up 3: a form with two fields: a track title and its BPM.
void main() => runApp(const MaterialApp(home: TrackFormScreen()));

class TrackFormScreen extends StatefulWidget {
  const TrackFormScreen({super.key});

  @override
  State<TrackFormScreen> createState() => _TrackFormScreenState();
}

class _TrackFormScreenState extends State<TrackFormScreen> {
  // Created once with the State, not in build(); disposed with it.
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _bpm = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _bpm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Submitted “${_title.text.trim()}” at ${_bpm.text} BPM'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit a track')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              validator: validateTitle,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _bpm,
              validator: validateBpm,
              keyboardType: TextInputType.number,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(labelText: 'BPM'),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _submit, child: const Text('Submit')),
          ],
        ),
      ),
    );
  }
}
