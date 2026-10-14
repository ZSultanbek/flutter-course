import 'dart:collection';

import 'package:flutter/material.dart';

import 'countdown.dart';

/// The stages a track goes through, in production order.
enum Stage {
  writing('Songwriting', Icons.edit_note),
  beatmaking('Beatmaking', Icons.piano),
  recording('Recording', Icons.mic),
  mixing('Mixing', Icons.tune),
  mastering('Mastering', Icons.graphic_eq);

  const Stage(this.label, this.icon);
  final String label;
  final IconData icon;

  Color color(ColorScheme scheme) => switch (this) {
    Stage.writing => scheme.primaryContainer,
    Stage.beatmaking => scheme.secondaryContainer,
    Stage.recording => scheme.tertiaryContainer,
    Stage.mixing => scheme.errorContainer,
    Stage.mastering => scheme.surfaceContainerHighest,
  };
}

/// One production session on a track: a stage, a time, a studio (or a
/// link when remote) and a limited number of producer slots.
class Session {
  const Session({
    required this.id,
    required this.title,
    required this.stage,
    required this.startsAt,
    required this.slots,
    this._producers = const [], // callers write `producers:` (Dart 3.13)
    this.remote = false,
    required this.location,
    this.brief,
    this.favourite = false,
  });

  Session.empty()
    : id = DateTime.now().microsecondsSinceEpoch.toString(),
      title = '',
      stage = Stage.writing,
      startsAt = DateTime.now(),
      slots = 4,
      _producers = const [],
      remote = false,
      location = '',
      brief = null,
      favourite = false;

  final String id;
  final String title;
  final Stage stage;
  final DateTime startsAt;
  final int slots;
  final List<String> _producers;
  final bool remote;
  final String location;
  final String? brief;
  final bool favourite;

  /// Read-only view: nobody outside can add or remove a producer.
  List<String> get producers => UnmodifiableListView(_producers);

  int get count => _producers.length;
  int get free => slots - count;
  bool get isFull => free <= 0;
  bool get isPast => startsAt.isBefore(DateTime.now());
  bool contains(String name) =>
      _producers.any((p) => p.toLowerCase() == name.toLowerCase());

  ({int taken, int free}) get places => (taken: count, free: free);

  Countdown countdownAt(DateTime now) => Countdown.of(startsAt, now);

  /// Display order: upcoming sessions by date, past ones last.
  static int byDatePastLast(Session a, Session b) {
    if (a.isPast != b.isPast) return a.isPast ? 1 : -1;
    return a.startsAt.compareTo(b.startsAt);
  }

  Session join(String name) => copyWith(producers: [..._producers, name]);

  Session leave(String name) => copyWith(
    producers: [
      for (final p in _producers)
        if (p.toLowerCase() != name.toLowerCase()) p,
    ],
  );

  /// [brief] is a function so that "set it to null" and "leave it alone"
  /// are different calls: `brief: () => null` clears it, omitting keeps it.
  Session copyWith({
    String? title,
    Stage? stage,
    DateTime? startsAt,
    int? slots,
    List<String>? producers,
    bool? remote,
    String? location,
    String? Function()? brief,
    bool? favourite,
  }) => Session(
    id: id,
    title: title ?? this.title,
    stage: stage ?? this.stage,
    startsAt: startsAt ?? this.startsAt,
    slots: slots ?? this.slots,
    producers: producers ?? _producers,
    remote: remote ?? this.remote,
    location: location ?? this.location,
    brief: brief != null ? brief() : this.brief,
    favourite: favourite ?? this.favourite,
  );
}
