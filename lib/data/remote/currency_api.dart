class CurrencyApi {
  // Dummy base rates (relative to INR)
  static const Map<String, double> _rates = {
    'INR': 1.0,
    'USD': 83.0,
    'EUR': 90.0,
  };

  Future<double> convert({
    required String from,
    required String to,
    required double amount,
  }) async {
    // Simulate network delay (like real API)
    await Future.delayed(const Duration(milliseconds: 300));

    if (!_rates.containsKey(from) || !_rates.containsKey(to)) {
      throw Exception('Unsupported currency');
    }

    // Step 1: Convert FROM → INR
    final amountInINR = amount * _rates[from]!;

    // Step 2: Convert INR → TO
    final convertedAmount = amountInINR / _rates[to]!;

    return convertedAmount;
  }
}
