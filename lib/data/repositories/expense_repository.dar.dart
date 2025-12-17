
import '../../core/utils/common_imports.dart';

class ExpenseRepository {
  final CurrencyApi api;
  final Box<ExpenseModel> expenseBox;
  final Box<SyncAction> syncBox;
  final FirestoreService firestore;

  ExpenseRepository(this.api, this.expenseBox, this.syncBox, this.firestore);

  List<ExpenseModel> getAllExpenses() {
    return expenseBox.values.toList();
  }

  Future<void> addExpense(ExpenseModel e, bool isOnline) async {
    e.isSynced = isOnline;
    await expenseBox.put(e.id, e);

    if (isOnline) {
      await firestore.uploadExpense(e);
    } else {
      syncBox.add(SyncAction(e.id, 'create'));
    }
  }

  Future<void> updateExpense(ExpenseModel e, bool isOnline) async {
    e.updatedAt = DateTime.now();
    e.isSynced = isOnline;
    await expenseBox.put(e.id, e);

    if (isOnline) {
      await firestore.uploadExpense(e);
    } else {
      syncBox.add(SyncAction(e.id, 'update'));
    }
  }

  Future<void> deleteExpense(ExpenseModel e, bool isOnline) async {
    await expenseBox.delete(e.id);

    if (isOnline) {
      await firestore.deleteExpense(e.id);
    } else {
      syncBox.add(SyncAction(e.id, 'delete'));
    }
  }

  Future<void> syncPending() async {
    for (final action in syncBox.values) {
      final expense = expenseBox.get(action.expenseId);

      if (action.action == 'delete') {
        await firestore.deleteExpense(action.expenseId);
      } else if (expense != null) {
        await firestore.uploadExpense(expense);
        expense.isSynced = true;
        await expense.save();
      }

      syncBox.delete(action.key);
    }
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
