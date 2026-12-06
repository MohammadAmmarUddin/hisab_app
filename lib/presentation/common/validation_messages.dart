import '../../core/money.dart';
import '../../core/note.dart';
import '../../l10n/app_localizations.dart';

String amountErrorMessage(AppLocalizations l10n, AmountInputError error) {
  return switch (error) {
    AmountInputError.empty => l10n.errorAmountEmpty,
    AmountInputError.invalid => l10n.errorAmountInvalid,
    AmountInputError.tooLarge => l10n.errorAmountTooLarge,
    AmountInputError.notPositive => l10n.errorAmountNotPositive,
  };
}

String noteErrorMessage(AppLocalizations l10n, NoteInputError error) {
  return switch (error) {
    NoteInputError.empty => l10n.errorNoteEmpty,
    NoteInputError.tooLong => l10n.errorNoteTooLong,
  };
}
