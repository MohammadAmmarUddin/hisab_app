const int maxNoteLength = 200;

enum NoteInputError { empty, tooLong }

class NoteParseResult {
  const NoteParseResult._(this.note, this.error);

  const NoteParseResult.valid(String value) : this._(value, null);

  const NoteParseResult.invalid(NoteInputError value) : this._(null, value);

  final String? note;
  final NoteInputError? error;

  bool get isValid => note != null;
}

/// Trims, removes control characters, and collapses whitespace.
NoteParseResult parseNote(String input) {
  var text = input.replaceAll(RegExp(r'[\u0000-\u001F\u007F-\u009F]'), ' ');
  text = text.replaceAll(RegExp(r'\s+'), ' ').trim();

  if (text.isEmpty) {
    return const NoteParseResult.invalid(NoteInputError.empty);
  }
  if (text.runes.length > maxNoteLength) {
    return const NoteParseResult.invalid(NoteInputError.tooLong);
  }
  return NoteParseResult.valid(text);
}
