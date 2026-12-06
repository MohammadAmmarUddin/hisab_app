import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../core/formatting.dart';
import '../../../core/money.dart';
import '../../../core/note.dart';
import '../../../domain/entities/expense.dart';
import '../../../l10n/app_localizations.dart';
import '../../common/validation_messages.dart';

enum ExpenseEditorOutcome { saved, deleted }

class ExpenseEditorSheet extends StatefulWidget {
  const ExpenseEditorSheet({
    super.key,
    required this.month,
    required this.onSave,
    this.expense,
    this.onDelete,
  });

  final DateTime month;
  final Expense? expense;
  final Future<void> Function(ExpenseDraft draft) onSave;
  final Future<void> Function()? onDelete;

  @override
  State<ExpenseEditorSheet> createState() => _ExpenseEditorSheetState();
}

class _ExpenseEditorSheetState extends State<ExpenseEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  late DateTime _date;
  bool _initialized = false;
  bool _busy = false;
  bool _saveFailed = false;

  @override
  void initState() {
    super.initState();
    _date = widget.expense?.date ?? defaultExpenseDate(widget.month);
    _noteController.text = widget.expense?.note ?? '';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final expense = widget.expense;
    if (expense != null) {
      final bengali = Localizations.localeOf(context).languageCode == 'bn';
      _amountController.text = formatMinorPlain(
        expense.amountMinor,
        bengali: bengali,
      );
      _amountController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _amountController.text.length,
      );
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate() || _busy) return;

    final amount = parseAmount(_amountController.text).minor!;
    final note = parseNote(_noteController.text).note!;
    setState(() {
      _busy = true;
      _saveFailed = false;
    });

    try {
      await widget.onSave(
        ExpenseDraft(amountMinor: amount, note: note, date: _date),
      );
      if (mounted) Navigator.of(context).pop(ExpenseEditorOutcome.saved);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _saveFailed = true;
        });
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(widget.month.year, widget.month.month),
      lastDate: lastDayOfMonth(widget.month),
    );
    if (picked != null && mounted) {
      setState(() => _date = dateOnly(picked));
    }
  }

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteExpenseTitle),
        content: Text(l10n.deleteExpenseMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.keep),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _busy) return;

    setState(() {
      _busy = true;
      _saveFailed = false;
    });
    try {
      await widget.onDelete!();
      if (mounted) Navigator.of(context).pop(ExpenseEditorOutcome.deleted);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _saveFailed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isEditing = widget.expense != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isEditing ? l10n.editExpense : l10n.addExpense,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (widget.onDelete != null)
                    IconButton(
                      onPressed: _busy ? null : _confirmDelete,
                      icon: const Icon(Icons.delete_outline),
                      color: scheme.error,
                      tooltip: l10n.delete,
                    ),
                  IconButton(
                    onPressed: _busy ? null : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    tooltip: l10n.close,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                autofocus: !isEditing,
                enabled: !_busy,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.amount,
                  prefixText: '$currencySymbol ',
                  hintText: '0',
                ),
                validator: (value) {
                  final result = parseAmount(value ?? '');
                  return result.isValid
                      ? null
                      : amountErrorMessage(l10n, result.error!);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _noteController,
                enabled: !_busy,
                minLines: 1,
                maxLines: 3,
                maxLength: maxNoteLength,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  labelText: l10n.note,
                  hintText: l10n.noteHint,
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  final result = parseNote(value ?? '');
                  return result.isValid
                      ? null
                      : noteErrorMessage(l10n, result.error!);
                },
              ),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: _busy ? null : _pickDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 20),
                label: Text(
                  '${l10n.date}: ${dateFieldLabel(_date, languageCode)}',
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              if (_saveFailed) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.somethingWentWrong,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
