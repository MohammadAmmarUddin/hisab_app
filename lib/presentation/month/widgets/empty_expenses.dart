import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

class EmptyExpenses extends StatelessWidget {
  const EmptyExpenses({
    super.key,
    required this.onAddExpense,
    required this.l10n,
  });

  final VoidCallback onAddExpense;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              size: 34,
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.noExpensesTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.noExpensesBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.tonalIcon(
            onPressed: onAddExpense,
            icon: const Icon(Icons.add),
            label: Text(l10n.addFirstExpense),
          ),
        ],
      ),
    );
  }
}
