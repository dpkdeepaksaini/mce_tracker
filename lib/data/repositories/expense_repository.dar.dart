import '../../core/utils/common_imports.dart';

class ExpenseRepository {
  final CurrencyApi api;
  final Box<ExpenseModel> expenseBox;
  final Box<SyncAction> syncBox;

  ExpenseRepository(this.api, this.expenseBox, this.syncBox);

  List<ExpenseModel> getAllExpenses() {
    return expenseBox.values.toList();
  }

  Future<void> addExpense(ExpenseModel expense, bool isOnline) async {
    expense.isSynced = isOnline;

    await expenseBox.put(expense.id, expense);

    if (!isOnline) {
      syncBox.add(SyncAction(expense.id, 'create'));
    }
  }

  Future<void> updateExpense(ExpenseModel expense, bool isOnline) async {
    expense.updatedAt = DateTime.now();
    expense.isSynced = isOnline;

    await expenseBox.put(expense.id, expense);

    if (!isOnline) {
      syncBox.add(SyncAction(expense.id, 'update'));
    }
  }

  Future<void> deleteExpense(ExpenseModel expense, bool isOnline) async {
    if (!isOnline) {
      syncBox.add(SyncAction(expense.id, 'delete'));
    }

    await expense.delete();
  }

  // server sync when internet is back
  Future<void> syncPending() async {
    if (syncBox.isEmpty) return;

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    for (final action in syncBox.values) {
      final expense = expenseBox.get(action.expenseId);

      if (expense != null) {
        expense.isSynced = true;
        await expense.save();
      }
    }

    await syncBox.clear();
  }

  Future<double> getTotalInBaseCurrency(
    List<ExpenseModel> expenses,
    String baseCurrency,
  ) async {
    double total = 0;

    for (final expense in expenses) {
      if (expense.currency == baseCurrency) {
        total += expense.amount;
      } else {
        final converted = await api.convert(
          from: expense.currency,
          to: baseCurrency,
          amount: expense.amount,
        );
        total += converted;
      }
    }

    return total;
  }
}
