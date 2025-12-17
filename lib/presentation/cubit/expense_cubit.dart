import 'dart:async';

import 'package:tracker/presentation/cubit/expense_state.dart';

import '../../core/utils/common_imports.dart';

class ExpenseCubit extends Cubit<ExpenseState> {
  final ExpenseRepository repository;
  final Connectivity _connectivity = Connectivity();
  late final StreamSubscription _connectivitySubscription;

  String baseCurrency = 'INR';
  ExpenseSummary summary = ExpenseSummary(baseCurrency: 'INR', total: 0);

  final Set<String> _deletingIds = {};

  ExpenseCubit(this.repository) : super(ExpenseInitial()) {
    _listenToConnectivity();
    loadExpenses();
  }

  Future<void> loadExpenses() async {
    emit(ExpenseLoading());

    final expenses = repository.getAllExpenses();
    await _calculateSummary(expenses);

    emit(
      ExpenseLoaded(
        expenses: expenses,
        summary: summary,
        deletingIds: _deletingIds,
      ),
    );
  }

  Future<void> addExpense(ExpenseModel expense) async {
    emit(ExpenseLoading());

    final isOnline = await _isOnline();
    await repository.addExpense(expense, isOnline);

    await loadExpenses();
  }

  Future<void> updateExpense(ExpenseModel expense) async {
    emit(ExpenseLoading());

    final isOnline = await _isOnline();
    await repository.updateExpense(expense, isOnline);

    await loadExpenses();
  }

  Future<void> deleteExpense(ExpenseModel expense) async {
    if (state is! ExpenseLoaded) return;

    _deletingIds.add(expense.id);

    emit(
      (state as ExpenseLoaded).copyWith(deletingIds: Set.from(_deletingIds)),
    );

    final isOnline = await _isOnline();
    await repository.deleteExpense(expense, isOnline);

    _deletingIds.remove(expense.id);

    final expenses = repository.getAllExpenses();
    await _calculateSummary(expenses);

    emit(
      ExpenseLoaded(
        expenses: expenses,
        summary: summary,
        deletingIds: _deletingIds,
      ),
    );
  }

  Future<void> _calculateSummary(List<ExpenseModel> expenses) async {
    summary = summary.copyWith(loading: true);

    final total = await repository.getTotalInBaseCurrency(
      expenses,
      baseCurrency,
    );

    summary = ExpenseSummary(
      baseCurrency: baseCurrency,
      total: total,
      loading: false,
    );
  }

  Future<void> changeBaseCurrency(String currency) async {
    if (state is! ExpenseLoaded) return;

    baseCurrency = currency;

    final expenses = (state as ExpenseLoaded).expenses;
    await _calculateSummary(expenses);

    emit((state as ExpenseLoaded).copyWith(summary: summary));
  }

  void _listenToConnectivity() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((
      status,
    ) async {
      if (status != ConnectivityResult.none) {
        await repository.syncPending();
        await loadExpenses();
      }
    });
  }

  Future<bool> _isOnline() async {
    final results = await _connectivity.checkConnectivity();

    final isOnline = results.any((r) => r != ConnectivityResult.none);

    print('connectivity results = $results');
    print('isOnline = $isOnline');

    return isOnline;
  }

  @override
  Future<void> close() {
    _connectivitySubscription.cancel();
    return super.close();
  }
}
