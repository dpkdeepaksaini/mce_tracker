import '../../core/utils/common_imports.dart';
class BaseCurrencySelector extends StatelessWidget {
  final String selected;
  final Function(String) onChanged;

  const BaseCurrencySelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final currencies = ['INR', 'USD', 'EUR'];

    return DropdownButton<String>(
      value: selected,
      items: currencies
          .map(
            (c) => DropdownMenuItem(
          value: c,
          child: Text(c),
        ),
      )
          .toList(),
      onChanged: (v) => onChanged(v!),
    );
  }
}
