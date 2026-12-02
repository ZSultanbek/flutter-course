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
