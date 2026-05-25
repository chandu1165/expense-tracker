import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../utils/money.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders'),
        actions: [
          IconButton(
            tooltip: 'Add reminder',
            onPressed: () => _showReminderDialog(context),
            icon: const Icon(Icons.add_alert),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.icon(
            onPressed: () => _showReminderDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Add bill reminder'),
          ),
          const SizedBox(height: 12),
          ...state.reminders.map(
            (reminder) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: CheckboxListTile(
                  value: reminder.isDone,
                  onChanged: (_) =>
                      context.read<AppState>().toggleReminder(reminder.id),
                  secondary: IconButton(
                    tooltip: 'Delete reminder',
                    onPressed: () =>
                        context.read<AppState>().deleteReminder(reminder.id),
                    icon: const Icon(Icons.delete_outline),
                  ),
                  title: Text(
                    reminder.title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    '${DateFormat.yMMMd().format(reminder.dueDate)}'
                    '${reminder.amount > 0 ? ' • ${formatMoney(reminder.amount, state.currency)}' : ''}'
                    '${reminder.note.isNotEmpty ? ' • ${reminder.note}' : ''}',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showReminderDialog(BuildContext context) async {
    final title = TextEditingController();
    final amount = TextEditingController();
    final note = TextEditingController();
    var dueDate = DateTime.now();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Bill reminder'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amount,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount'),
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Due date'),
                  subtitle: Text(DateFormat.yMMMd().format(dueDate)),
                  trailing: const Icon(Icons.event),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 1),
                      ),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      initialDate: dueDate,
                    );
                    if (picked != null) setState(() => dueDate = picked);
                  },
                ),
                TextField(
                  controller: note,
                  decoration: const InputDecoration(labelText: 'Note'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final parsedAmount = double.tryParse(amount.text) ?? 0;
                if (title.text.trim().isEmpty) return;
                await dialogContext.read<AppState>().addReminder(
                  title: title.text.trim(),
                  dueDate: dueDate,
                  amount: parsedAmount,
                  note: note.text.trim(),
                );
                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
