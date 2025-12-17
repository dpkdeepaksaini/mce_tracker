import '../../core/utils/common_imports.dart';
abstract class ExpenseState {}

class ExpenseInitial extends ExpenseState {}
class ExpenseLoading extends ExpenseState {}

class ExpenseLoaded extends ExpenseState {
  final List<ExpenseModel> expenses;
  final ExpenseSummary summary;
  final Set<String> deletingIds;

  ExpenseLoaded({
    required this.expenses,
    required this.summary,
    this.deletingIds = const {},
  });

  ExpenseLoaded copyWith({
    List<ExpenseModel>? expenses,
    ExpenseSummary? summary,
    Set<String>? deletingIds,
  }) {
    return ExpenseLoaded(
      expenses: expenses ?? this.expenses,
      summary: summary ?? this.summary,
      deletingIds: deletingIds ?? this.deletingIds,
    );
  }
}
