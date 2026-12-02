/// The three stages of the festival. Every artist plays on one of them.
enum FestivalStage {
  main('Main Stage'),
  tent('Electro Tent'),
  club('Night Club');

  const FestivalStage(this.label);

  final String label;
}

/// The lineup puts artists on stages in turn: 1 → main, 2 → tent, 3 → club…
FestivalStage stageOf(int artistId) =>
    FestivalStage.values[(artistId - 1) % FestivalStage.values.length];

String? validateUsername(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Enter your username';
  if (v.length < 3) return 'At least 3 characters';
  return null;
}

String? validatePassword(String? value) {
  final v = value ?? '';
  if (v.isEmpty) return 'Enter your password';
  if (v.length < 4) return 'At least 4 characters';
  return null;
}
