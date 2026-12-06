import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../../domain/entities/expense.dart';
import '../../../l10n/app_localizations.dart';
import '../month_controller.dart';
import 'day_header.dart';
import 'empty_expenses.dart';
import 'expense_tile.dart';
import 'summary_card.dart';

class MonthBody extends StatelessWidget {
  const MonthBody({
    super.key,
    required this.controller,
    required this.scrollController,
    required this.onEditSalary,
    required this.onAddExpense,
    required this.onEditExpense,
  });

  final MonthController controller;
  final ScrollController scrollController;
  final VoidCallback onEditSalary;
  final VoidCallback onAddExpense;
  final ValueChanged<Expense> onEditExpense;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;

    if (controller.isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.loadFailed) {
      return _LoadFailed(onRetry: controller.load, l10n: l10n);
    }

    final rows = _buildRows(controller.expenses);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: SummaryCard(
            summary: controller.summary,
            languageCode: languageCode,
            onEditSalary: onEditSalary,
            l10n: l10n,
          ),
        ),
        Expanded(
          child: CustomScrollView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              if (controller.expenses.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyExpenses(onAddExpense: onAddExpense, l10n: l10n),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.builder(
                    itemCount: rows.length,
                    itemBuilder: (context, index) {
                      final row = rows[index];
                      return switch (row) {
                        _DayRow() => DayHeader(
                          date: row.date,
                          languageCode: languageCode,
                          l10n: l10n,
                        ),
                        _ExpenseRow() => ExpenseTile(
                          expense: row.expense,
                          languageCode: languageCode,
                          onTap: () => onEditExpense(row.expense),
                        ),
                      };
                    },
                  ),
                ),
              if (controller.isLoadingMore)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                )
              else if (controller.loadMoreFailed)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Column(
                      children: [
                        Text(
                          l10n.loadMoreFailed,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        TextButton(
                          onPressed: controller.retryLoadMore,
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 96)),
            ],
          ),
        ),
      ],
    );
  }

  List<_Row> _buildRows(List<Expense> expenses) {
    final rows = <_Row>[];
    DateTime? lastDay;
    for (final expense in expenses) {
      if (lastDay == null || !isSameDay(lastDay, expense.date)) {
        rows.add(_DayRow(expense.date));
        lastDay = expense.date;
      }
      rows.add(_ExpenseRow(expense));
    }
    return rows;
  }
}

sealed class _Row {
  const _Row();
}

class _DayRow extends _Row {
  const _DayRow(this.date);

  final DateTime date;
}

class _ExpenseRow extends _Row {
  const _ExpenseRow(this.expense);

  final Expense expense;
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry, required this.l10n});

  final VoidCallback onRetry;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: scheme.error),
            const SizedBox(height: 16),
            Text(
              l10n.couldNotLoad,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      ),
    );
  }
}
