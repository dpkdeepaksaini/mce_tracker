import 'package:tracker/presentation/cubit/expense_state.dart';
import '../../core/utils/common_imports.dart';
import 'package:intl/intl.dart';

class ExpenseListPage extends StatelessWidget {
  const ExpenseListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ExpenseCubit>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          BaseCurrencySelector(
            selected: cubit.baseCurrency,
            onChanged: cubit.changeBaseCurrency,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: ExpenseSummaryCard(summary: cubit.summary),
          ),
          Expanded(
            child: BlocBuilder<ExpenseCubit, ExpenseState>(
              builder: (context, state) {
                if (state is ExpenseLoading || state is ExpenseInitial) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is ExpenseLoaded) {
                  if (state.expenses.isEmpty) {
                    return const Center(child: Text('No expenses yet'));
                  }

                  return ListView.builder(
                    itemCount: state.expenses.length,
                    itemBuilder: (_, i) {
                      final e = state.expenses[i];
                      final isDeleting = state.deletingIds.contains(e.id);

                      return expenseTile(
                        e: e,
                        isDeleting: isDeleting,
                        onEdit: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddExpensePage(expense: e),
                            ),
                          );
                        },
                        onDelete: () {
                          context.read<ExpenseCubit>().deleteExpense(e);
                        },
                      );
                    },
                  );
                }

                return const SizedBox();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddExpensePage()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget expenseTile({
    required ExpenseModel e,
    required bool isDeleting,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    e.category,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const Spacer(),
                Icon(
                  e.isSynced ? Icons.cloud_done : Icons.cloud_off,
                  size: 18,
                  color: e.isSynced ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 6),
                // Amount
                Text(
                  '${e.amount.toStringAsFixed(0)} ${e.currency}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              e.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),

            const SizedBox(height: 6),

            Row(
              children: [
                // Date
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('dd MMM yyyy').format(e.date),
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),

                const Spacer(),

                // Edit
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: onEdit,
                ),

                // Delete / Loader
                isDeleting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : IconButton(
                        icon: const Icon(
                          Icons.delete,
                          size: 20,
                          color: Colors.redAccent,
                        ),
                        onPressed: onDelete,
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
