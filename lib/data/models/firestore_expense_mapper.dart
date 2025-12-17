import '../../core/utils/common_imports.dart';

class FirestoreExpenseMapper {
  static Map<String, dynamic> toMap(ExpenseModel e) {
    return {
      'id': e.id,
      'title': e.title,
      'amount': e.amount,
      'currency': e.currency,
      'category': e.category,
      'date': e.date.toIso8601String(),
      'updatedAt': e.updatedAt.toIso8601String(),
    };
  }

  static ExpenseModel fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'],
      title: map['title'],
      amount: map['amount'],
      currency: map['currency'],
      category: map['category'],
      date: DateTime.parse(map['date']),
      updatedAt: DateTime.parse(map['updatedAt']),
      isSynced: true,
    );
  }
}
