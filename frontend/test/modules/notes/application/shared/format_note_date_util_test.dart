import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/shared/format_note_date_util.dart';

void main() {
  final now = DateTime(2026, 12, 3, 18, 30);

  group('formatNoteDateUtil', () {
    test('shows the time for today', () {
      expect(
        formatNoteDateUtil(DateTime(2026, 12, 3, 9, 5), now: now),
        '09:05',
      );
    });

    test('shows day and month for earlier this year', () {
      expect(formatNoteDateUtil(DateTime(2026, 3, 14), now: now), '14 Mar');
    });

    test('adds the year for previous years', () {
      expect(
        formatNoteDateUtil(DateTime(2025, 12, 31), now: now),
        '31 Dec 2025',
      );
    });
  });
}
