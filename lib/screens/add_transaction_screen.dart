import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/account.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../providers/app_state.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key, this.transaction});

  final MoneyTransaction? transaction;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  late DateTime _date;
  late String _category;
  late String _paymentMethod;
  late TransactionType _type;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _titleController = TextEditingController(text: transaction?.title ?? '');
    _amountController = TextEditingController(
      text: transaction == null ? '' : transaction.amount.toStringAsFixed(0),
    );
    _notesController = TextEditingController(text: transaction?.notes ?? '');
    _date = transaction?.date ?? DateTime.now();
    _category = transaction?.category ?? expenseCategories.first.name;
    _paymentMethod = transaction?.paymentMethod ?? defaultAccounts.first.name;
    _type = transaction?.type ?? TransactionType.expense;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      appBar: canPop
          ? AppBar(
              title: Text(_isEditing ? 'Edit transaction' : 'Add transaction'),
            )
          : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (!canPop) ...[
              Text(
                'Add transaction',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Record expenses, income, wallet method, notes, and date.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
            ],
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<TransactionType>(
                    segments: const [
                      ButtonSegment(
                        value: TransactionType.expense,
                        label: Text('Expense'),
                        icon: Icon(Icons.north_east),
                      ),
                      ButtonSegment(
                        value: TransactionType.income,
                        label: Text('Income'),
                        icon: Icon(Icons.south_west),
                      ),
                    ],
                    selected: {_type},
                    onSelectionChanged: (value) {
                      setState(() {
                        _type = value.first;
                        if (_type == TransactionType.income &&
                            expenseCategories.any(
                              (item) => item.name == _category,
                            )) {
                          _category = 'Salary';
                        } else if (_type == TransactionType.expense &&
                            !expenseCategories.any(
                              (item) => item.name == _category,
                            )) {
                          _category = expenseCategories.first.name;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _titleController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Title cannot be empty.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixIcon: Icon(Icons.currency_rupee),
                    ),
                    validator: (value) {
                      final amount = double.tryParse(value ?? '');
                      if (amount == null || amount <= 0) {
                        return 'Please enter a valid amount.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: _categoryItems(),
                    onChanged: (value) =>
                        setState(() => _category = value ?? _category),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _paymentMethod,
                    decoration: const InputDecoration(
                      labelText: 'Payment method',
                      prefixIcon: Icon(Icons.account_balance_wallet),
                    ),
                    items: defaultAccounts
                        .map(
                          (account) => DropdownMenuItem(
                            value: account.name,
                            child: Text(account.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(
                      () => _paymentMethod = value ?? _paymentMethod,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: Theme.of(context).dividerColor),
                    ),
                    leading: const Icon(Icons.event),
                    title: const Text('Date'),
                    subtitle: Text(DateFormat.yMMMMd().format(_date)),
                    trailing: const Icon(Icons.edit_calendar),
                    onTap: _pickDate,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesController,
                    minLines: 3,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Notes',
                      alignLabelWithHint: true,
                      prefixIcon: Icon(Icons.notes),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _submit,
                    icon: Icon(_isEditing ? Icons.check : Icons.add),
                    label: Text(
                      _isEditing ? 'Update transaction' : 'Save transaction',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<DropdownMenuItem<String>> _categoryItems() {
    if (_type == TransactionType.income) {
      return const [
        DropdownMenuItem(value: 'Salary', child: Text('Salary')),
        DropdownMenuItem(
          value: 'Additional Income',
          child: Text('Additional Income'),
        ),
      ];
    }
    return expenseCategories
        .map(
          (category) => DropdownMenuItem(
            value: category.name,
            child: Text(category.name),
          ),
        )
        .toList();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(DateTime.now().year - 5),
      lastDate: DateTime(DateTime.now().year + 1),
      initialDate: _date,
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AppState>();
    final amount = double.parse(_amountController.text);
    if (_isEditing) {
      await state.updateTransaction(
        widget.transaction!.copyWith(
          title: _titleController.text.trim(),
          amount: amount,
          category: _category,
          date: _date,
          paymentMethod: _paymentMethod,
          notes: _notesController.text.trim(),
          type: _type,
        ),
      );
    } else {
      await state.addTransaction(
        title: _titleController.text.trim(),
        amount: amount,
        category: _category,
        date: _date,
        paymentMethod: _paymentMethod,
        notes: _notesController.text.trim(),
        type: _type,
      );
      _titleController.clear();
      _amountController.clear();
      _notesController.clear();
      setState(() {
        _date = DateTime.now();
        _category = _type == TransactionType.expense
            ? expenseCategories.first.name
            : 'Salary';
      });
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing ? 'Transaction updated.' : 'Transaction saved.',
        ),
      ),
    );
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }
}
