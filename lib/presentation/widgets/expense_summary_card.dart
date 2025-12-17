

import '../../core/utils/common_imports.dart';
class ExpenseSummaryCard extends StatelessWidget {
  final ExpenseSummary summary;

  const ExpenseSummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: summary.loading
          ? const CircularProgressIndicator()
          : Card(
        key: ValueKey(summary.total),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text(
                'Total Expenses',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                '${summary.total.toStringAsFixed(2)} ${summary.baseCurrency}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
