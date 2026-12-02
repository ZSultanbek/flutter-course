import 'package:flutter_test/flutter_test.dart';
import 'package:warmup3_track_form/validators.dart';

void main() {
  test('BPM must be a whole number from 40 to 240', () {
    expect(validateBpm('128'), isNull);
    expect(validateBpm('39'), 'Between 40 and 240');
    expect(validateBpm('fast'), 'BPM is a whole number');
  });
}
