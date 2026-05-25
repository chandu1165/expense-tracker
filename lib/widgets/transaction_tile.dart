import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/category.dart';
import '../models/transaction.dart';
import '../utils/money.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    required this.currency,
    required this.onEdit,
    required this.onDelete,
    required this.onOpen,
  });

  final MoneyTransaction transaction;
  final AppCurrency currency;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final category = isIncome
        ? const ExpenseCategory(
            name: 'Income',
            icon: Icons.south_west,
            color: Color(0xFF22C55E),
          )
        : categoryByName(transaction.category);
    final amountColor = isIncome
        ? const Color(0xFF16A34A)
        : const Color(0xFFDC2626);
    final prefix = isIncome ? '+' : '-';

    return Dismissible(
      key: ValueKey(transaction.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFDC2626),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      child: Card(
        child: ListTile(
          minVerticalPadding: 12,
          onTap: onOpen,
          leading: CircleAvatar(
            backgroundColor: category.color.withValues(alpha: 0.14),
            child: Icon(category.icon, color: category.color, size: 20),
          ),
          title: Text(
            transaction.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            '${transaction.category} • ${transaction.paymentMethod} • ${DateFormat.MMMd().format(transaction.date)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$prefix${formatMoney(transaction.amount, currency)}',
                    style: TextStyle(
                      color: amountColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    transaction.notes.isEmpty ? 'No notes' : transaction.notes,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
              IconButton(
                tooltip: 'Edit transaction',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
