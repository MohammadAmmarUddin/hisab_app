import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../data/expense_repository.dart';
import '../../data/month_repository.dart';
import '../../domain/entities/expense.dart';
import '../../l10n/app_localizations.dart';
import '../settings/settings_controller.dart';
import '../settings/settings_sheet.dart';
import 'month_controller.dart';
import 'widgets/expense_editor_sheet.dart';
import 'widgets/month_body.dart';
import 'widgets/month_picker_sheet.dart';
import 'widgets/month_switcher.dart';
import 'widgets/salary_sheet.dart';

class MonthPage extends StatefulWidget {
  const MonthPage({
    super.key,
    required this.monthRepository,
    required this.expenseRepository,
    required this.settingsController,
  });

  final MonthRepository monthRepository;
  final ExpenseRepository expenseRepository;
  final SettingsController settingsController;

  @override
  State<MonthPage> createState() => _MonthPageState();
}

class _MonthPageState extends State<MonthPage> with WidgetsBindingObserver {
  static final DateTime _firstMonth = DateTime(2000);
  static final DateTime _lastMonth = DateTime(2100, 12);

  final ScrollController _scrollController = ScrollController();
  late DateTime _selectedMonth;
  late DateTime _knownCurrentMonth;
  late MonthController _controller;
  Timer? _monthRolloverTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _knownCurrentMonth = monthStart(DateTime.now());
    _selectedMonth = _knownCurrentMonth;
    _controller = _createController(_selectedMonth)..load();
    _scrollController.addListener(_handleScroll);
    _scheduleMonthRollover();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _monthRolloverTimer?.cancel();
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _syncCurrentMonth();
    _scheduleMonthRollover();
  }

  void _scheduleMonthRollover() {
    _monthRolloverTimer?.cancel();
    final now = DateTime.now();
    final nextMonth = DateTime(now.year, now.month + 1);
    _monthRolloverTimer = Timer(
      nextMonth.difference(now) + const Duration(seconds: 1),
      () {
        _syncCurrentMonth();
        _scheduleMonthRollover();
      },
    );
  }

  void _syncCurrentMonth() {
    final currentMonth = monthStart(DateTime.now());
    if (currentMonth == _knownCurrentMonth) return;

    final wasOnCurrentMonth = _selectedMonth == _knownCurrentMonth;
    _knownCurrentMonth = currentMonth;
    if (wasOnCurrentMonth && mounted) {
      _selectMonth(currentMonth);
    }
  }

  MonthController _createController(DateTime month) {
    return MonthController(
      year: month.year,
      month: month.month,
      monthRepository: widget.monthRepository,
      expenseRepository: widget.expenseRepository,
    );
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 700) {
      _controller.loadMore();
    }
  }

  void _selectMonth(DateTime month) {
    final normalized = monthStart(month);
    if (normalized == _selectedMonth) return;

    final previous = _controller;
    final next = _createController(normalized);
    setState(() {
      _selectedMonth = normalized;
      _controller = next;
    });
    previous.dispose();
    next.load();

    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  void _stepMonth(int delta) {
    final candidate = addMonths(_selectedMonth, delta);
    if (candidate.isBefore(_firstMonth) || candidate.isAfter(_lastMonth)) {
      return;
    }
    _selectMonth(candidate);
  }

  void _handleHorizontalDrag(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity > 300) {
      _stepMonth(-1);
    } else if (velocity < -300) {
      _stepMonth(1);
    }
  }

  Future<void> _pickMonth() async {
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => MonthPickerSheet(
        selectedMonth: _selectedMonth,
        firstMonth: _firstMonth,
        lastMonth: _lastMonth,
      ),
    );
    if (picked != null && mounted) {
      _selectMonth(picked);
    }
  }

  Future<void> _openSettings() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => SettingsSheet(controller: widget.settingsController),
    );
  }

  Future<void> _editSalary() async {
    final controller = _controller;
    if (!controller.isReady) return;

    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => SalarySheet(
        initialMinor: controller.summary.salaryMinor,
        onSave: controller.setSalary,
      ),
    );
    if (!mounted || changed != true || !identical(_controller, controller)) {
      return;
    }
    _showMessage(AppLocalizations.of(context).salaryUpdated);
  }

  Future<void> _openExpenseEditor(Expense? expense) async {
    final controller = _controller;
    if (!controller.isReady) return;

    final outcome = await showModalBottomSheet<ExpenseEditorOutcome>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ExpenseEditorSheet(
        month: _selectedMonth,
        expense: expense,
        onSave: (draft) async {
          if (expense == null) {
            await controller.addExpense(draft);
            return;
          }
          await controller.updateExpense(
            Expense(
              id: expense.id,
              monthId: expense.monthId,
              amountMinor: draft.amountMinor,
              note: draft.note,
              date: draft.date,
              createdAtMs: expense.createdAtMs,
            ),
          );
        },
        onDelete: expense == null
            ? null
            : () => controller.deleteExpense(expense),
      ),
    );
    if (!mounted || outcome == null || !identical(_controller, controller)) {
      return;
    }

    final l10n = AppLocalizations.of(context);
    if (outcome == ExpenseEditorOutcome.saved) {
      _showMessage(expense == null ? l10n.expenseAdded : l10n.expenseUpdated);
    } else if (expense != null) {
      _showDeletedMessage(expense, controller, l10n);
    }
  }

  void _showDeletedMessage(
    Expense expense,
    MonthController controller,
    AppLocalizations l10n,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.expenseDeleted),
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () async {
              if (!mounted || !identical(_controller, controller)) return;
              try {
                await controller.restoreExpense(expense);
              } catch (_) {
                if (!mounted) return;
                final current = AppLocalizations.of(context);
                messenger
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(content: Text(current.somethingWentWrong)),
                  );
              }
            },
          ),
        ),
      );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final controller = _controller;
        final l10n = AppLocalizations.of(context);
        final languageCode = Localizations.localeOf(context).languageCode;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.appTitle),
            actions: [
              IconButton(
                onPressed: _openSettings,
                icon: const Icon(Icons.settings_outlined),
                tooltip: l10n.settings,
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                MonthSwitcher(
                  month: _selectedMonth,
                  languageCode: languageCode,
                  onPrevious: _selectedMonth.isAfter(_firstMonth)
                      ? () => _stepMonth(-1)
                      : null,
                  onNext: _selectedMonth.isBefore(_lastMonth)
                      ? () => _stepMonth(1)
                      : null,
                  onPickMonth: _pickMonth,
                  l10n: l10n,
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onHorizontalDragEnd: _handleHorizontalDrag,
                    child: MonthBody(
                      controller: controller,
                      scrollController: _scrollController,
                      onEditSalary: _editSalary,
                      onAddExpense: () => _openExpenseEditor(null),
                      onEditExpense: _openExpenseEditor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: controller.isReady
                ? () => _openExpenseEditor(null)
                : null,
            icon: const Icon(Icons.add),
            label: Text(l10n.addExpense),
          ),
        );
      },
    );
  }
}
