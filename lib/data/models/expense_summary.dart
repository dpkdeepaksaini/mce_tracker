class ExpenseSummary {
  final String baseCurrency;
  final double total;
  final bool loading;

  ExpenseSummary({
    required this.baseCurrency,
    required this.total,
    this.loading = false,
  });

  ExpenseSummary copyWith({
    String? baseCurrency,
    double? total,
    bool? loading,
  }) {
    return ExpenseSummary(
      baseCurrency: baseCurrency ?? this.baseCurrency,
      total: total ?? this.total,
      loading: loading ?? this.loading,
    );
  }
}
