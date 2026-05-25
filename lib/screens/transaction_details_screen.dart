import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../models/transaction.dart';
import '../providers/app_state.dart';
import '../utils/money.dart';
import 'add_transaction_screen.dart';

class TransactionDetailsScreen extends StatelessWidget {
  const TransactionDetailsScreen({super.key, required this.transaction});

  final MoneyTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final latest = state.transactions.firstWhere(
      (item) => item.id == transaction.id,
      orElse: () => transaction,
    );
    final isIncome = latest.type == TransactionType.income;
    final category = isIncome
        ? const ExpenseCategory(
            name: 'Income',
            icon: Icons.south_west,
            color: Color(0xFF22C55E),
          )
        : categoryByName(latest.category);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction details'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AddTransactionScreen(transaction: latest),
                ),
              );
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: () async {
              await context.read<AppState>().deleteTransaction(latest.id);
              if (context.mounted) Navigator.of(context).pop();
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: category.color.withValues(alpha: 0.14),
                    child: Icon(category.icon, color: category.color, size: 32),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    latest.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${isIncome ? '+' : '-'}${formatMoney(latest.amount, state.currency)}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: isIncome
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFDC2626),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _DetailRow(
            label: 'Category',
            value: latest.category,
            icon: Icons.category,
          ),
          _DetailRow(
            label: 'Payment method',
            value: latest.paymentMethod,
            icon: Icons.account_balance_wallet,
          ),
          _DetailRow(
            label: 'Date',
            value: DateFormat.yMMMMd().format(latest.date),
            icon: Icons.event,
          ),
          _DetailRow(
            label: 'Notes',
            value: latest.notes.isEmpty ? 'No notes' : latest.notes,
            icon: Icons.notes,
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }
}
