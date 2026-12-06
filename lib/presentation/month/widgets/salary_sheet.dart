import 'package:material_ui/material_ui.dart';

import '../../../core/money.dart';
import '../../../l10n/app_localizations.dart';
import '../../common/validation_messages.dart';

class SalarySheet extends StatefulWidget {
  const SalarySheet({
    super.key,
    required this.initialMinor,
    required this.onSave,
  });

  final int initialMinor;
  final Future<void> Function(int salaryMinor) onSave;

  @override
  State<SalarySheet> createState() => _SalarySheetState();
}

class _SalarySheetState extends State<SalarySheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  bool _initialized = false;
  bool _saving = false;
  bool _saveFailed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (widget.initialMinor > 0) {
      final bengali = Localizations.localeOf(context).languageCode == 'bn';
      _amountController.text = formatMinorPlain(
        widget.initialMinor,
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
    super.dispose();
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate() || _saving) return;

    final amount = parseAmount(_amountController.text, allowZero: true).minor!;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });

    try {
      await widget.onSave(amount);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveFailed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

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
                      widget.initialMinor == 0
                          ? l10n.setSalary
                          : l10n.editSalary,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close),
                    tooltip: l10n.close,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                autofocus: true,
                enabled: !_saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l10n.amount,
                  prefixText: '$currencySymbol ',
                  hintText: '0',
                ),
                validator: (value) {
                  final result = parseAmount(value ?? '', allowZero: true);
                  return result.isValid
                      ? null
                      : amountErrorMessage(l10n, result.error!);
                },
                onFieldSubmitted: (_) => _save(),
              ),
              if (_saveFailed) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.somethingWentWrong,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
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
