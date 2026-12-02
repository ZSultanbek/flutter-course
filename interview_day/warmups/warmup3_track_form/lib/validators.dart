/// Plain functions: no widgets, so a unit test can call them directly.
String? validateTitle(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Give the track a title';
  if (v.length > 40) return 'At most 40 characters';
  return null;
}

/// Beats per minute: a whole number from 40 to 240.
String? validateBpm(String? value) {
  final bpm = int.tryParse(value?.trim() ?? '');
  if (bpm == null) return 'BPM is a whole number';
  if (bpm < 40 || bpm > 240) return 'Between 40 and 240';
  return null;
}
