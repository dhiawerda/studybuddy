import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/format/app_format.dart';

void main() {
  test('shortDate gives day, short month and year', () {
    expect(AppFormat.shortDate(DateTime(2026, 12, 8)), '8 Dec 2026');
    expect(AppFormat.shortDate(DateTime(2027, 1, 31)), '31 Jan 2027');
  });

  test('count groups thousands with a space', () {
    expect(AppFormat.count(0), '0');
    expect(AppFormat.count(1240), '1 240');
    expect(AppFormat.count(20000), '20 000');
  });
}
