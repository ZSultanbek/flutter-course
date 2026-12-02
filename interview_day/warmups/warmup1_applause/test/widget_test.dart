import 'package:flutter_test/flutter_test.dart';
import 'package:warmup1_applause/main.dart';

void main() {
  test('clap and hush change the shared count, never below zero', () {
    final meter = ApplauseMeter()
      ..clap()
      ..clap()
      ..hush()
      ..hush()
      ..hush();
    expect(meter.claps, 0);
  });
}
