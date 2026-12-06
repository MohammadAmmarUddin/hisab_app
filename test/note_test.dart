import 'package:flutter_test/flutter_test.dart';
import 'package:hisab/core/note.dart';

void main() {
  group('parseNote', () {
    test('trims and collapses whitespace', () {
      expect(parseNote('  Lunch   with\tteam ').note, 'Lunch with team');
      expect(parseNote('Line one\nLine two').note, 'Line one Line two');
    });

    test('removes control characters', () {
      expect(parseNote('Tea\u0000and snack').note, 'Tea and snack');
    });

    test('rejects empty notes', () {
      expect(parseNote('   ').error, NoteInputError.empty);
    });

    test('rejects notes over the limit', () {
      expect(parseNote('a' * 201).error, NoteInputError.tooLong);
      expect(parseNote('a' * 200).isValid, isTrue);
    });
  });
}
