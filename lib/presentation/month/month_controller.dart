import 'package:flutter/foundation.dart';

import '../../core/dates.dart';
import '../../data/expense_repository.dart';
import '../../data/month_repository.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/month_record.dart';
import '../../domain/entities/month_summary.dart';

class MonthController extends ChangeNotifier {
  MonthController({
    required this.year,
    required this.month,
    required this.monthRepository,
    required this.expenseRepository,
    this.pageSize = 60,
  }) : assert(pageSize > 0 && pageSize <= 100);

  final int year;
  final int month;
  final int pageSize;

  final MonthRepository monthRepository;
  final ExpenseRepository expenseRepository;

  MonthRecord? _record;
  MonthSummary _summary = const MonthSummary.empty();
  List<Expense> _expenses = const [];
  bool _isInitialLoading = true;
  bool _loadFailed = false;
  bool _isLoadingMore = false;
  bool _loadMoreFailed = false;
  bool _hasMore = false;
  int _loadToken = 0;
  int _listVersion = 0;
  bool _disposed = false;

  MonthRecord? get record => _record;
  MonthSummary get summary => _summary;
  List<Expense> get expenses => _expenses;
  bool get isInitialLoading => _isInitialLoading;
  bool get loadFailed => _loadFailed;
  bool get isLoadingMore => _isLoadingMore;
  bool get loadMoreFailed => _loadMoreFailed;
  bool get hasMore => _hasMore;
  bool get isReady => _record != null && !_isInitialLoading && !_loadFailed;

  Future<void> load() async {
    final token = ++_loadToken;
    _listVersion++;
    _isInitialLoading = true;
    _loadFailed = false;
    _loadMoreFailed = false;
    _notify();

    try {
      final record = await monthRepository.getOrCreate(year, month);
      final summary = await monthRepository.readSummary(record.id);
      final firstPage = await expenseRepository.page(
        record.id,
        limit: pageSize,
      );
      if (_disposed || token != _loadToken) return;

      _record = record;
      _summary = summary;
      _expenses = List.unmodifiable(firstPage);
      _hasMore = firstPage.length == pageSize;
      _isInitialLoading = false;
    } catch (_) {
      if (_disposed || token != _loadToken) return;
      _isInitialLoading = false;
      _loadFailed = true;
    }
    _notify();
  }

  Future<void> loadMore() async {
    final record = _record;
    if (record == null ||
        _isInitialLoading ||
        _isLoadingMore ||
        _loadMoreFailed ||
        !_hasMore ||
        _expenses.isEmpty) {
      return;
    }

    _isLoadingMore = true;
    _loadMoreFailed = false;
    _notify();

    final version = _listVersion;
    try {
      final next = await expenseRepository.page(
        record.id,
        limit: pageSize,
        before: _expenses.last,
      );
      if (_disposed || version != _listVersion) return;
      _expenses = List.unmodifiable([..._expenses, ...next]);
      _hasMore = next.length == pageSize;
    } catch (_) {
      if (_disposed || version != _listVersion) return;
      _loadMoreFailed = true;
    } finally {
      _isLoadingMore = false;
      _notify();
    }
  }

  Future<void> retryLoadMore() async {
    _loadMoreFailed = false;
    _notify();
    await loadMore();
  }

  Future<void> setSalary(int salaryMinor) async {
    final record = _requireRecord();
    await monthRepository.setSalary(record.id, salaryMinor);
    _summary = await monthRepository.readSummary(record.id);
    _notify();
  }

  Future<void> addExpense(ExpenseDraft draft) async {
    final record = _requireRecord();
    await expenseRepository.create(
      monthId: record.id,
      amountMinor: draft.amountMinor,
      note: draft.note,
      date: draft.date,
    );
    await _reloadFirstPage(record);
  }

  Future<void> updateExpense(Expense expense) async {
    final record = _requireRecord();
    final index = _expenses.indexWhere((item) => item.id == expense.id);
    final previous = index == -1 ? null : _expenses[index];

    await expenseRepository.update(expense);

    // A changed day can move the item across the keyset boundary.
    if (previous != null && !isSameDay(previous.date, expense.date)) {
      await _reloadFirstPage(record);
      return;
    }

    _summary = await monthRepository.readSummary(record.id);
    if (index != -1) {
      final updated = [..._expenses];
      updated[index] = expense;
      updated.sort(_compareNewestFirst);
      _expenses = List.unmodifiable(updated);
    }
    _listVersion++;
    _notify();
  }

  Future<void> deleteExpense(Expense expense) async {
    final record = _requireRecord();
    await expenseRepository.delete(record.id, expense.id);
    _summary = await monthRepository.readSummary(record.id);
    _expenses = List.unmodifiable(
      _expenses.where((item) => item.id != expense.id),
    );
    _listVersion++;
    _notify();
  }

  Future<void> restoreExpense(Expense expense) async {
    final record = _requireRecord();
    if (_expenses.any((item) => item.id == expense.id)) return;

    await expenseRepository.restore(expense);
    _summary = await monthRepository.readSummary(record.id);
    final restored = [..._expenses, expense]..sort(_compareNewestFirst);
    _expenses = List.unmodifiable(restored);
    _listVersion++;
    _notify();
  }

  Future<void> _reloadFirstPage(MonthRecord record) async {
    final summary = await monthRepository.readSummary(record.id);
    final firstPage = await expenseRepository.page(record.id, limit: pageSize);
    _summary = summary;
    _expenses = List.unmodifiable(firstPage);
    _hasMore = firstPage.length == pageSize;
    _loadMoreFailed = false;
    _listVersion++;
    _notify();
  }

  MonthRecord _requireRecord() {
    final record = _record;
    if (record == null) {
      throw StateError('Month is not ready');
    }
    return record;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

int _compareNewestFirst(Expense a, Expense b) {
  final byDate = b.date.compareTo(a.date);
  return byDate != 0 ? byDate : b.id.compareTo(a.id);
}
