import '../models/session.dart';

/// Twelve sessions, dated relative to today so the app never goes stale.
List<Session> seedSessions() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime at(int days, int hour, [int minute = 0]) =>
      today.add(Duration(days: days, hours: hour, minutes: minute));

  return [
    // Mandatory: a 60-character title.
    Session(
      id: 's01',
      title: 'Steppe Lights (Extended Club Mix) - vocal comping and tuning',
      stage: Stage.recording,
      startsAt: at(2, 14),
      slots: 4,
      producers: const ['Aida', 'Dias'],
      location: 'Studio A, KBTU main building',
      brief: 'Bring your own headphones. Lead vocal takes are already in.',
    ),
    // Mandatory: an item at its limit.
    Session(
      id: 's02',
      title: 'Midnight Drive - mixdown',
      stage: Stage.mixing,
      startsAt: at(1, 18, 30),
      slots: 3,
      producers: const ['Madina', 'Alikhan', 'Zhanel'],
      location: 'Studio B',
      brief: 'Drums and bass first, then the synth bus.',
      favourite: true,
    ),
    // Mandatory: a past item.
    Session(
      id: 's03',
      title: 'Almaty Rain - topline writing',
      stage: Stage.writing,
      startsAt: at(-3, 11),
      slots: 5,
      producers: const ['Arman', 'Kamila', 'Yerlan'],
      location: 'Writing room 2',
      brief: 'Chorus melody is locked, verses still open.',
    ),
    // Mandatory: an item with the mode on (remote -> the location is a link).
    Session(
      id: 's04',
      title: 'Neon Nomad - beat sketch',
      stage: Stage.beatmaking,
      startsAt: at(3, 20),
      slots: 6,
      producers: const ['Aruzhan'],
      remote: true,
      location: 'https://meet.example.com/neon-nomad',
      brief: 'Share your screen with the DAW project open.',
    ),
    // Mandatory: an item without the optional text.
    Session(
      id: 's05',
      title: 'Golden Hour - final master',
      stage: Stage.mastering,
      startsAt: at(5, 10),
      slots: 2,
      producers: const ['Timur'],
      location: 'Mastering suite',
    ),
    Session(
      id: 's06',
      title: 'Paper Planes - drum programming',
      stage: Stage.beatmaking,
      startsAt: at(1, 12),
      slots: 8,
      producers: const ['Dana', 'Sanzhar', 'Amina', 'Bekzat'],
      location: 'Studio A',
      brief: 'Reference track: anything from the last Daft Punk album.',
    ),
    Session(
      id: 's07',
      title: 'Golden Hour - lyric session',
      stage: Stage.writing,
      startsAt: at(4, 16),
      slots: 4,
      location: 'Writing room 1',
      brief: 'Second verse needs a new angle.',
    ),
    Session(
      id: 's08',
      title: 'Midnight Drive - guitar overdubs',
      stage: Stage.recording,
      startsAt: at(-1, 15),
      slots: 3,
      producers: const ['Inkar', 'Daniyar'],
      location: 'Live room',
      brief: 'Two rhythm guitars, one lead.',
    ),
    Session(
      id: 's09',
      title: 'Neon Nomad - remote vocal feedback',
      stage: Stage.mixing,
      startsAt: at(6, 19),
      slots: 10,
      producers: const ['Ayan', 'Tomiris', 'Aida'],
      remote: true,
      location: 'https://meet.example.com/neon-feedback',
      favourite: true,
    ),
    Session(
      id: 's10',
      title: 'Almaty Rain - piano and strings',
      stage: Stage.recording,
      startsAt: at(7, 13),
      slots: 5,
      producers: const ['Kamila'],
      location: 'Live room',
      brief: 'String quartet booked for two hours.',
    ),
    Session(
      id: 's11',
      title: 'Steppe Lights - stem mastering',
      stage: Stage.mastering,
      startsAt: at(9, 11),
      slots: 3,
      location: 'Mastering suite',
      brief: 'Deliver stems for the club and the radio edit.',
    ),
    Session(
      id: 's12',
      title: 'Paper Planes - rough mix',
      stage: Stage.mixing,
      startsAt: at(10, 17),
      slots: 4,
      producers: const ['Dias', 'Madina'],
      location: 'Studio B',
      brief: 'Balance only, no plugins on the master yet.',
    ),
  ];
}
