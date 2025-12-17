import 'package:tracker/presentation/widgets/animated_category_selector.dart';

import '../../core/utils/common_imports.dart';
class AddExpensePage extends StatefulWidget {
  final ExpenseModel? expense;

  const AddExpensePage({super.key, this.expense});


  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _formKey = GlobalKey<FormState>();

  final titleCtrl = TextEditingController();
  final amountCtrl = TextEditingController();

  String? selectedCurrency = 'INR';
  String? selectedCategory;
  DateTime? selectedDate = DateTime.now();

  final currencies = ['INR', 'USD', 'EUR'];
  @override
  void initState() {
    super.initState();

    if (widget.expense != null) {
      final e = widget.expense!;
      titleCtrl.text = e.title;
      amountCtrl.text = e.amount.toString();
      selectedCurrency = e.currency;
      selectedCategory = e.category;
      selectedDate = e.date;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.expense == null
            ? 'Add Expense'
            : 'Edit Expense'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title is required';
                  }
                  if (value.length < 3) {
                    return 'Title must be at least 3 characters';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),
              TextFormField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Amount is required';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null) {
                    return 'Enter a valid number';
                  }
                  if (amount <= 0) {
                    return 'Amount must be greater than zero';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedCurrency,
                decoration: const InputDecoration(labelText: 'Currency'),
                items: currencies
                    .map((c) =>
                    DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => selectedCurrency = v),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select currency';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),
              Text(
                'Category',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),

              GestureDetector(
                onTap: () => _showCategorySelector(context),
                child: FormField<String>(
                  validator: (_) {
                    if (selectedCategory == null) {
                      return 'Please select category';
                    }
                    return null;
                  },
                  builder: (state) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Chip(
                          label: Text(
                            selectedCategory ?? 'Select Category',
                          ),
                        ),
                        if (state.hasError)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              state.errorText!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          )
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),
              FormField<DateTime>(
                validator: (_) {
                  if (selectedDate == null) {
                    return 'Please select date';
                  }
                  return null;
                },
                builder: (state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Date: ${selectedDate!.toLocal().toString().split(' ')[0]}',
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: _pickDate,
                            child: const Text('Pick Date'),
                          ),
                        ],
                      ),
                      if (state.hasError)
                        Text(
                          state.errorText!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveExpense,
                  child: const Text('Save Expense'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveExpense() {
    if (!_formKey.currentState!.validate()) return;

    final isEdit = widget.expense != null;

    final expense = ExpenseModel(
      id: isEdit ? widget.expense!.id : const Uuid().v4(),
      title: titleCtrl.text.trim(),
      amount: double.parse(amountCtrl.text),
      currency: selectedCurrency!,
      category: selectedCategory!,
      date: selectedDate!,
      updatedAt: DateTime.now(),
      isSynced: isEdit ? widget.expense!.isSynced : false,
    );

    if (isEdit) {
      context.read<ExpenseCubit>().updateExpense(expense);
    } else {
      context.read<ExpenseCubit>().addExpense(expense);
    }

    Navigator.pop(context);
  }


  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDate: selectedDate!,
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  void _showCategorySelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 20),
          child: AnimatedCategorySelector(
            onSelect: (category) {
              setState(() => selectedCategory = category);
              Navigator.pop(context);
            },
          ),
        );
      },
    );
  }
}

