import '../utils/format.dart';

/// How long a session runs after it starts.
const sessionLength = Duration(hours: 2);

sealed class Countdown {
  const Countdown();

  factory Countdown.of(DateTime startsAt, DateTime now) {
    final diff = startsAt.difference(now);
    if (!diff.isNegative) return Upcoming(diff);
    final elapsed = -diff;
    return elapsed < sessionLength ? Started(elapsed) : const Ended();
  }
}

class Upcoming extends Countdown {
  const Upcoming(this.left);
  final Duration left;
}

class Started extends Countdown {
  const Started(this.elapsed);
  final Duration elapsed;
}

class Ended extends Countdown {
  const Ended();
}

String describeCountdown(Countdown c) => switch (c) {
  Upcoming(:final left) => 'Starts in ${formatDuration(left)}',
  Started(:final elapsed) => 'Started ${formatDuration(elapsed)} ago',
  Ended() => 'Ended',
};
