import '../../core/utils/common_imports.dart';

class FirestoreService {
  final _collection = FirebaseFirestore.instance.collection('expenses');

  Future<void> uploadExpense(ExpenseModel expense) async {
    await _collection
        .doc(expense.id)
        .set(FirestoreExpenseMapper.toMap(expense));
  }

  Future<void> deleteExpense(String id) async {
    await _collection.doc(id).delete();
  }

  Future<ExpenseModel?> fetchExpense(String id) async {
    final doc = await _collection.doc(id).get();
    if (!doc.exists) return null;
    return FirestoreExpenseMapper.fromMap(doc.data()!);
  }
}
